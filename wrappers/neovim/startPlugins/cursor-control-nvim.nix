{ fetchFromGitHub, vimUtils }:

vimUtils.buildVimPlugin {
  name = "cursor-control.nvim";

  src = fetchFromGitHub {
    owner = "llakala";
    repo = "cursor-control.nvim";
    rev = "3cba81056004229f48e040ebd173e78aa0fd606c";
    hash = "sha256-TIBeAo0GmhhwxyVEMCyEu7hAI5PJwAHugi5t5+yGjl4=";
  };
}
