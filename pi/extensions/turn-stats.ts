import type { EntryRenderer, ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Text } from "@earendil-works/pi-tui";

const ENTRY_TYPE = "turn-stats";
const LEGACY_ENTRY_TYPE = "output-tps";

type ModelDetails = { id: string; provider?: string; effort?: string };
type SavedModelDetails = Partial<ModelDetails> & { name?: string }; // Legacy summaries saved a display name.
type TurnSummary = { model?: SavedModelDetails; wallMs?: number; rate?: number };
type TurnState = {
	turnStartedAt?: number;
	streamStartedAt?: number;
	lastModel?: ModelDetails;
	streamingMs: number;
	outputTokens: number;
};

function newTurn(turnStartedAt?: number): TurnState {
	return { turnStartedAt, streamingMs: 0, outputTokens: 0 };
}

function formatDuration(ms: number): string {
	const seconds = Math.floor(ms / 1000);
	const minutes = Math.floor(seconds / 60);
	return minutes > 0 ? `${minutes}m ${seconds % 60}s` : `${seconds}s`;
}

const renderSummary: EntryRenderer<TurnSummary> = (entry, _options, theme) => {
	const { model, wallMs, rate } = entry.data ?? {};
	const parts: string[] = [];
	const modelLabel = model?.id && model.provider ? `${model.provider}/${model.id}` : model?.id || model?.name;
	if (modelLabel) {
		parts.push(modelLabel);
		if (model?.effort) parts.push(model.effort);
	}
	if (typeof wallMs === "number" && Number.isFinite(wallMs)) parts.push(formatDuration(wallMs));
	if (typeof rate === "number" && Number.isFinite(rate)) parts.push(`${rate.toFixed(1)} tok/s`);
	return parts.length ? new Text(theme.fg("dim", parts.join(" · ")), 1, 0) : undefined;
};

export default function (pi: ExtensionAPI) {
	pi.registerEntryRenderer(ENTRY_TYPE, renderSummary);
	// Keep summaries already saved by tps.ts visible in older sessions.
	pi.registerEntryRenderer(LEGACY_ENTRY_TYPE, renderSummary);

	let turn = newTurn();

	pi.on("agent_start", () => {
		turn.turnStartedAt ??= performance.now();
	});

	pi.on("message_start", ({ message }) => {
		if (message.role === "user") turn = newTurn(performance.now());
		if (message.role === "assistant") turn.streamStartedAt = undefined;
	});

	pi.on("message_update", ({ assistantMessageEvent: update }) => {
		if (update.type === "text_start" || update.type === "thinking_start" || update.type === "toolcall_start") {
			turn.streamStartedAt ??= performance.now();
		}
	});

	pi.on("message_end", ({ message }, ctx) => {
		if (message.role !== "assistant") return;
		const streamStartedAt = turn.streamStartedAt;
		turn.streamStartedAt = undefined;
		if (message.stopReason === "error" || message.stopReason === "aborted") return;

		const streamEndedAt = performance.now();
		const activeModel = ctx.model;
		const isActiveModel = activeModel?.provider === message.provider && activeModel?.id === message.model;
		turn.lastModel = {
			id: message.model,
			provider: message.provider,
			effort: message.thinkingLevel ?? message.providerThinkingLevel ?? (isActiveModel ? ctx.thinkingLevel : undefined),
		};

		if (streamStartedAt === undefined) return;
		const ms = streamEndedAt - streamStartedAt;
		// Pi already includes reported reasoning tokens in output.
		const tokens = message.usage.output;
		if (ms <= 0 || !Number.isFinite(tokens) || tokens <= 0) return;
		turn.streamingMs += ms;
		turn.outputTokens += tokens;
	});

	pi.on("agent_settled", ({ aborted }, ctx) => {
		const { turnStartedAt, lastModel, streamingMs, outputTokens } = turn;
		turn = newTurn();
		if (aborted || !ctx.hasUI || !lastModel) return;

		const rate = streamingMs > 0 ? (1000 * outputTokens) / streamingMs : undefined;
		const turnEndedAt = performance.now();
		const wallMs = turnStartedAt === undefined ? undefined : turnEndedAt - turnStartedAt;
		pi.appendEntry<TurnSummary>(ENTRY_TYPE, { model: lastModel, wallMs, rate });
	});
}
