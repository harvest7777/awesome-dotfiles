function publish-writeups --description 'Publish the Obsidian vault writeups/ folder to the personal site (copy, build, commit, push). Extra args go to the script, e.g. --no-push.'
    node ~/Developer/projects/personal-site/scripts/publish-writeups.mjs $argv
end
