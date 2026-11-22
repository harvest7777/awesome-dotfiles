-- Competitive programming: pull problems from the browser (needs the
-- competitive-companion extension), run them against every sample in a UI with
-- a diff view, and stress test against a bruteforce. pp() output lands in the
-- runner's stderr pane. Successor to competitest.nvim.
return {
  'FrancescoDerme/tuna.nvim',
  -- its keymaps come from setup(), so it can't wait for a key or command
  lazy = false,
  opts = {
    -- match <leader>cc and cpr: g++-15 for <bits/stdc++.h>, -DLOCAL so pp() prints
    compile_command = {
      cpp = {
        exec = 'g++-15',
        args = { '-std=c++17', '-DLOCAL', '-g', '-O2', '-Wall', '$(FNAME)', '-o', '$(FNOEXT)' },
      },
    },
    -- test/1.in, test/1.out, ... falling back to what competitive-companion writes
    testcases_directory = 'test',
    testcases_input_file_format = { '$(TCNUM).in', 'input$(TCNUM).txt' },
    testcases_output_file_format = { '$(TCNUM).out', 'output$(TCNUM).txt' },
    -- solutions start from the template new.sh uses; helpers use tuna's starters
    scaffold = { templates = { solution = '~/Developer/problems/template.$(FEXT)' } },
    -- downloads land next to the hand-made problems
    downloaded_problems_path = '$(HOME)/Developer/problems/$(PROBLEM)/main.$(FEXT)',
    downloaded_contests_directory = '$(HOME)/Developer/problems/$(CONTEST)',
    downloaded_contests_problems_path = '$(PROBLEM)/main.$(FEXT)',
    -- :Tuna lib (<leader>jl) picks snippets out of these files, by TUNALIB marks
    library = { path = '~/Developer/problems/library' },
    keymaps = { preset = '<leader>j' },
  },
}
