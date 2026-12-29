// /subagents-toggle turns the pi-subagents tools on or off in this session. Off by default:
// their descriptions cost tokens on every request. A resumed session keeps its choice.
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const ENTRY = "subagents-toggle";
const isSubagentTool = (name: string) => /^(subagent|contact_supervisor)/.test(name);

export default function (pi: ExtensionAPI) {
  if (process.env.PI_SUBAGENT_CHILD) return; // a helper needs its tools to report back

  const set = (on: boolean) => {
    const others = pi.getActiveTools().filter((name) => !isSubagentTool(name));
    // the plugin's other tools ("deferred") are not meant to be sent every time
    const subagents = pi.getAllTools().filter((tool) => ["direct", "model-only"].includes(tool.exposure)).map((tool) => tool.name).filter(isSubagentTool);
    pi.setActiveTools(on ? [...others, ...subagents] : others);
  };
  const saved = (ctx: any): boolean =>
    ctx.sessionManager.getBranch().findLast((e: any) => e.type === "custom" && e.customType === ENTRY)?.data.on ?? false;

  pi.on("session_start", (_event, ctx) => set(saved(ctx)));
  pi.registerCommand("subagents-toggle", {
    description: "Turn subagents on or off in this session",
    handler: async (_args, ctx) => {
      const on = !pi.getActiveTools().some(isSubagentTool); // not saved(): /tree can go back past it
      set(on);
      pi.appendEntry(ENTRY, { on });
      ctx.ui.notify(`Subagents ${on ? "on" : "off"}`, "info");
    },
  });
}
