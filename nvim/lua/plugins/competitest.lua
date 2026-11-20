-- Competitive programming: pull problems from the browser (needs the
-- competitive-companion extension), then run them against every sample in a
-- UI with a diff view. pp() output shows up in the stderr pane.
return {
  'xeluxee/competitest.nvim',
  dependencies = 'MunifTanjim/nui.nvim',
  cmd = 'CompetiTest',
  keys = {
    { '<leader>jr', '<cmd>CompetiTest run<cr>', desc = 'Run testcases' },
    { '<leader>jR', '<cmd>CompetiTest run_no_compile<cr>', desc = 'Run without recompiling' },
    { '<leader>ju', '<cmd>CompetiTest show_ui<cr>', desc = 'Reopen the results UI' },
    { '<leader>ja', '<cmd>CompetiTest add_testcase<cr>', desc = 'Add a testcase' },
    { '<leader>je', '<cmd>CompetiTest edit_testcase<cr>', desc = 'Edit a testcase' },
    { '<leader>jd', '<cmd>CompetiTest delete_testcase<cr>', desc = 'Delete a testcase' },
    { '<leader>jl', '<cmd>CompetiTest receive persistently<cr>', desc = 'Listen for companion' },
    { '<leader>jp', '<cmd>CompetiTest receive problem<cr>', desc = 'Receive one problem' },
    { '<leader>jc', '<cmd>CompetiTest receive contest<cr>', desc = 'Receive a whole contest' },
    { '<leader>jt', '<cmd>CompetiTest receive testcases<cr>', desc = 'Receive testcases only' },
    { '<leader>js', '<cmd>CompetiTest receive stop<cr>', desc = 'Stop listening' },
  },
  opts = {
    -- match <leader>cc and cpr: g++-15 for <bits/stdc++.h>, -DLOCAL so pp() prints
    compile_command = {
      cpp = {
        exec = 'g++-15',
        args = { '-std=c++17', '-DLOCAL', '-g', '-O2', '-Wall', '$(FNAME)', '-o', '$(FNOEXT)' },
      },
    },
    -- test/1.in, test/1.out, ... instead of main_input0.txt beside the source
    testcases_directory = './test',
    testcases_input_file_format = '$(TCNUM).in',
    testcases_output_file_format = '$(TCNUM).out',
    -- received problems land next to the hand-made ones from new.sh
    template_file = { cpp = '~/Developer/problems/template.cpp' },
    received_files_extension = 'cpp',
    received_problems_path = '$(HOME)/Developer/problems/$(PROBLEM)/main.$(FEXT)',
    received_contests_directory = '$(HOME)/Developer/problems/$(CONTEST)',
    received_contests_problems_path = '$(PROBLEM)/main.$(FEXT)',
  },
}
