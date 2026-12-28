// Ask before the bash tool runs: git commit/push, ssh/scp/sftp, sudo, ptc.
// Where nobody can answer (pi -p, subagents) the command is blocked.
// A reminder, not a sandbox: a script that calls these inside is not seen.
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const RISKY = [
  /\bgit(\s+-\S+(\s+[^-\s]\S*)?)*\s+(commit|push)\b/,
  /(^|[\s;&|(`"'=])(\/usr)?(\/bin\/)?(ssh|scp|sftp|sudo|ptc)(?=[\s"']|$)/m,
];

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    if (event.toolName !== "bash") return;
    const command = String(event.input.command);
    if (!RISKY.some((pattern) => pattern.test(command))) return;
    if (!ctx.hasUI) {
      return { block: true, reason: "Needs the user's approval, and nobody can answer here. Don't work around it: report the exact command so the user can run it." };
    }
    if ((await ctx.ui.select(`Run this?\n\n  ${command}`, ["No", "Yes"])) !== "Yes") {
      return { block: true, reason: "The user said no. Don't work around it." };
    }
  });
}
