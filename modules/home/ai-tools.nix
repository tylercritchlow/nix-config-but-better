# Coding CLIs and desktop agents.
{ pkgs, ... }:
{
  home.packages = [
    pkgs.cursor-cli
    pkgs.codex
    pkgs.grok-bot
  ];
}
