#!/usr/bin/env ruby
# frozen_string_literal: true
# The corpus edits for the incomplete-record-selectors removal, from the
# measurement's site list (_build-work/irs-sites.txt). Most sites take a
# primed total helper (`sel'`, the selector written out as a case with an
# error alternative) defined in the same module; the rest are rewritten
# by hand below. Every anchor must occur exactly once.
R = File.expand_path('..', __dir__)
E = File.join(R, 'external-packages')
NM = 'No match in record selector'

def read(path) = File.read(path)
def write(path, text)
  File.write(path, text)
  puts "wrote #{path.sub(R + '/', '')}"
end
def edit(path, pairs)
  text = read(path)
  pairs.each do |old, new|
    n = text.scan(old).size
    abort "#{path}: #{n} matches for #{old.inspect[0, 80]}" unless n == 1
    text = text.sub(old, new)
  end
  write(path, text)
end
def after(path, anchor, text) = edit(path, [[anchor, anchor + text]])
def append(path, text)
  t = read(path)
  t += "\n" unless t.end_with?("\n")
  write(path, t + text)
end
# The string index of a compiler column: a tab advances to the next
# multiple of 8 (git-annex is tab-indented).
def index_at(line, col)
  v = 1
  line.each_char.with_index do |ch, i|
    return i if v == col
    v += ch == "\t" ? 8 - ((v - 1) % 8) : 1
  end
  line.size
end
# Replace the selector at each (line, col) with its primed name.
def prime(path, sites)
  lines = read(path).lines
  sites.group_by { |l, _, _| l }.each do |l, group|
    line = lines[l - 1]
    group.sort_by { |_, c, _| -c }.each do |_, c, name|
      i = index_at(line, c)
      abort "#{path}:#{l}:#{c}: expected #{name}, found #{line[i, name.size + 2].inspect}" unless line[i, name.size] == name && line[i + name.size] !~ /[A-Za-z0-9_']/
      line = line[0, i] + name + "'" + line[(i + name.size)..]
    end
    lines[l - 1] = line
  end
  write(path, lines.join)
end

sites = Hash.new { |h, k| h[k] = [] }
File.read(File.join(R, '_build-work', 'irs-sites.txt')).each_line do |ln|
  loc, _code, field = ln.chomp.split("\t")
  path, l, c = loc.split(':')
  sites[File.join(R, path)] << [l.to_i, c.to_i, field]
end
done = []
primed = lambda do |rel|
  path = File.join(R, rel)
  abort "no sites for #{rel}" unless sites.key?(path)
  prime(path, sites[path])
  done << path
end
special = ->(rel) { done << File.join(R, rel) }

# already applied by the first run: every edited file with sites
`git -C #{R} diff --name-only`.lines.each { |l| p = File.join(R, l.chomp); done << p if sites.key?(p) }

# ---- xmlhtml ----------------------------------------------------------------
xt = 'external-packages/xmlhtml/test/src/Text/XmlHtml/DocumentTests.hs'
special.call(xt)
edit(File.join(R, xt), [
  ["import Prelude (fromInteger)\n", "import Prelude (fromInteger)\nimport Prelude (error)\n"],
  ["    let elm = Element  \"foo\" [] []\n    let txt = TextNode \"\"\n    let cmt = Comment  \"\"\n",
   "    let elm = Element  \"foo\" [] []\n"],
  ["    assertBool  \"txt tag\"   $ isBottom (elementTag'      txt)\n" \
   "    assertBool  \"txt attr\"  $ isBottom (elementAttrs'    txt)\n" \
   "    assertBool  \"txt child\" $ isBottom (elementChildren' txt)\n" \
   "    assertBool  \"cmt tag\"   $ isBottom (elementTag'      cmt)\n" \
   "    assertBool  \"cmt attr\"  $ isBottom (elementAttrs'    cmt)\n" \
   "    assertBool  \"cmt child\" $ isBottom (elementChildren' cmt)\n", '']
])
append(File.join(R, xt), <<-'HS')

-- A selector of a field that only an element has is an error in this
-- compiler: the element's fields, written out.
elementTag' (Element { elementTag = t }) = t
elementTag' _ = error "No match in record selector elementTag"

elementAttrs' (Element { elementAttrs = a }) = a
elementAttrs' _ = error "No match in record selector elementAttrs"

elementChildren' (Element { elementChildren = c }) = c
elementChildren' _ = error "No match in record selector elementChildren"
HS

# ---- persistent ---------------------------------------------------------------
pu = 'external-packages/vendored/persistent/Database/Persist/Sql/Util.hs'
primed.call(pu)
edit(File.join(R, pu), [
  ["-- TODO: incorporate the table names into a sum type\nmkUpdateText'\n",
   "-- A selector of a field that a backend-specific update lacks is an error\n" \
   "-- in this compiler: the update's operation, written out.\n" \
   "updateUpdate' :: Update record -> PersistUpdate\n" \
   "updateUpdate' (Update { updateUpdate = u }) = u\n" \
   "updateUpdate' (BackendUpdate _) = error \"No match in record selector updateUpdate\"\n" \
   "\n" \
   "-- TODO: incorporate the table names into a sum type\nmkUpdateText'\n"]
])

# ---- weeder -------------------------------------------------------------------
wd = 'external-packages/weeder/src/Weeder.hs'
special.call(wd)
edit(File.join(R, wd), [
  ["    getClassNames =\n      Set.map cls\n      . getEvVarSources\n",
   "    getClassNames =\n" \
   "      -- A selector of a field that only an instance binding has is an\n" \
   "      -- error in this compiler: the class, written out\n" \
   "      Set.map (\\case { EvInstBind { cls = c } -> c; _ -> error \"No match in record selector cls\" })\n" \
   "      . getEvVarSources\n"]
])

# ---- hakyll -------------------------------------------------------------------
hk = 'external-packages/hakyll/lib/Hakyll/Main.hs'
primed.call(hk)
edit(File.join(R, hk), [
  ["import System.IO (IO)\n", "import System.IO (IO)\nimport Prelude (error)\n"],
  ["--------------------------------------------------------------------------------\nhakyllWithExitCodeAndArgs :: Config.Configuration ->\n",
   "--------------------------------------------------------------------------------\n" \
   "-- | A selector of a field that only the check command has is an error in\n" \
   "-- this compiler: its option, written out.\n" \
   "internal_links' :: Command -> Bool\n" \
   "internal_links' (Check { internal_links = b }) = b\n" \
   "internal_links' _ = error \"No match in record selector internal_links\"\n" \
   "\n" \
   "\n" \
   "--------------------------------------------------------------------------------\nhakyllWithExitCodeAndArgs :: Config.Configuration ->\n"]
])

# ---- cabal-install (in the tree, built by the corpus's cabal project) --------
ci = 'libraries/Cabal/cabal-install/src/Distribution/Client/ProjectPlanning.hs'
primed.call(ci)
append(File.join(R, ci), <<-'HS')

-- A selector of a field that a local repository lacks is an error in this
-- compiler: the remote repository of a remote or secure one, written out.
repoRemote' :: Repo -> RemoteRepo
repoRemote' (RepoRemote { repoRemote = r }) = r
repoRemote' (RepoSecure { repoRemote = r }) = r
repoRemote' (RepoLocalNoIndex {}) = error "No match in record selector repoRemote"
HS

missing = sites.keys - done
abort "sites not covered: #{missing.inspect}" unless missing.empty?
puts "all #{sites.keys.size} files covered"
