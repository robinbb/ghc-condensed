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
# Replace the selector at each (line, col) with its primed name.
def prime(path, sites)
  lines = read(path).lines
  sites.group_by { |l, _, _| l }.each do |l, group|
    line = lines[l - 1]
    group.sort_by { |_, c, _| -c }.each do |_, c, name|
      abort "#{path}:#{l}:#{c}: expected #{name}, found #{line[c - 1, name.size + 2].inspect}" unless line[c - 1, name.size] == name && line[c - 1 + name.size] !~ /[A-Za-z0-9_']/
      line = line[0, c - 1] + name + "'" + line[(c - 1 + name.size)..]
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

# ---- aeson: the tag field name of a TaggedObject encoding -----------------
%w[aeson projects/cabal/vendored/aeson-2.3.2.0 projects/libtests/vendored/aeson-2.3.2.0
   projects/purescript/vendored/aeson-2.2.5.1].each do |d|
  th = File.join(E, d, 'src/Data/Aeson/TH.hs')
  edit(th, [["      tagFieldNameAppender =\n          if inTaggedObject then (tagFieldName (sumEncoding opts) :) else id\n",
             "      tagFieldNameAppender =\n          if inTaggedObject then (tagFieldName' (sumEncoding opts) :) else id\n" \
             "      -- A selector of a field that one encoding alone has is an error in\n" \
             "      -- this compiler: the tag field name of a TaggedObject, written out.\n" \
             "      tagFieldName' (TaggedObject { tagFieldName = tfn }) = tfn\n" \
             "      tagFieldName' _ = error \"#{NM} tagFieldName\"\n"]])
  fj = File.join(E, d, 'src/Data/Aeson/Types/FromJSON.hs')
  edit(fj, [["                [tagFieldName (sumEncoding opts) | fromTaggedSum] <>\n" \
             "                (fieldLabelModifier opts <$> fieldNames (undefined :: f a) [])\n",
             "                [tagFieldName' (sumEncoding opts) | fromTaggedSum] <>\n" \
             "                (fieldLabelModifier opts <$> fieldNames (undefined :: f a) [])\n" \
             "            -- A selector of a field that one encoding alone has is an\n" \
             "            -- error in this compiler: the tag field name of a\n" \
             "            -- TaggedObject, written out.\n" \
             "            tagFieldName' (TaggedObject { tagFieldName = tfn }) = tfn\n" \
             "            tagFieldName' _ = error \"#{NM} tagFieldName\"\n"]])
  special.call("external-packages/#{d}/src/Data/Aeson/TH.hs")
  special.call("external-packages/#{d}/src/Data/Aeson/Types/FromJSON.hs")
end

# ---- QuickCheck: the failing labels and classes, matched in the branch ----
{ 'vendored/QuickCheck' => 6, 'projects/purescript/vendored/QuickCheck-2.18.0.0' => 6,
  'projects/cabal/vendored/QuickCheck-2.14.3' => 8, 'projects/libtests/vendored/QuickCheck-2.15.0.1' => 8 }.each do |d, ind|
  f = File.join(E, d, 'src/Test/QuickCheck/Features.hs')
  i = ' ' * ind
  edit(f, [["#{i}let feats' = features (failingLabels res) (failingClasses res)\n" \
            "#{i}case res of\n" \
            "#{i}  Failure{reason = \"New feature found\"} -> do\n",
            "#{i}case res of\n" \
            "#{i}  Failure{reason = \"New feature found\", failingLabels = ls, failingClasses = cs} -> do\n" \
            "#{i}    let feats' = features ls cs\n"]])
  special.call("external-packages/#{d}/src/Test/QuickCheck/Features.hs")
end

# ---- regex-tdfa: the index of the simple patterns ---------------------------
%w[regex-tdfa projects/cabal/vendored/regex-tdfa-1.3.2.7 projects/purescript/vendored/regex-tdfa-1.3.2.7].each do |d|
  f = File.join(E, d, 'lib/Text/Regex/TDFA/TNFA.hs')
  edit(f, [["    let target = IMap.singleton i [(getDoPa pIn,pre++post)]\n    in case pIn of\n",
            "    let target = IMap.singleton i [(dopa,pre++post)]\n" \
            "        -- A selector of a field that not every pattern has is an error\n" \
            "        -- in this compiler: the index of the simple patterns, written out.\n" \
            "        dopa = case pIn of\n" \
            "          PChar { getDoPa = d } -> d\n" \
            "          PEscape { getDoPa = d } -> d\n" \
            "          PDot { getDoPa = d } -> d\n" \
            "          PAny { getDoPa = d } -> d\n" \
            "          PAnyNot { getDoPa = d } -> d\n" \
            "          PCarat { getDoPa = d } -> d\n" \
            "          PDollar { getDoPa = d } -> d\n" \
            "          _ -> err \"#{NM} getDoPa\"\n" \
            "    in case pIn of\n"]])
  special.call("external-packages/#{d}/lib/Text/Regex/TDFA/TNFA.hs")
end

# ---- HTTP -----------------------------------------------------------------
tcp = 'external-packages/projects/cabal/vendored/HTTP-4000.5.0/Network/TCP.hs'
primed.call(tcp)
after(File.join(R, tcp), "connHooks' x = connHooks x\n", <<-'HS')

-- A selector of a field that the closed connection lacks is an error in
-- this compiler: the fields of an open connection, written out.
connHandle' :: Conn a -> Handle
connHandle' MkConn{connHandle = h} = h
connHandle' ConnClosed = error "No match in record selector connHandle"

connBuffer' :: Conn a -> BufferOp a
connBuffer' MkConn{connBuffer = b} = b
connBuffer' ConnClosed = error "No match in record selector connBuffer"

connInput' :: Conn a -> Maybe a
connInput' MkConn{connInput = i} = i
connInput' ConnClosed = error "No match in record selector connInput"

connCloseEOF' :: Conn a -> Bool
connCloseEOF' MkConn{connCloseEOF = b} = b
connCloseEOF' ConnClosed = error "No match in record selector connCloseEOF"
HS
auth = 'external-packages/projects/cabal/vendored/HTTP-4000.5.0/Network/HTTP/Auth.hs'
primed.call(auth)
after(File.join(R, auth), "import Prelude (fromIntegral)\n", "import Prelude (error)\n")
append(File.join(R, auth), <<-'HS')

-- A selector of a field that basic authentication lacks is an error in
-- this compiler: the digest's nonce, written out.
auNonce' :: Authority -> String
auNonce' AuthDigest{auNonce = n} = n
auNonce' AuthBasic{} = error "No match in record selector auNonce"
HS

# ---- safecopy -------------------------------------------------------------
sc = 'external-packages/safecopy/src/Data/SafeCopy/SafeCopy.hs'
primed.call(sc)
after(File.join(R, sc), "data DatatypeInfo =\n    ConstructorCount {_size :: Word8}\n  | ConstructorInfo {_size :: Word8, _code :: Word8}\n  deriving Show\n", <<-'HS')

-- A selector of a field that the constructor count lacks is an error in
-- this compiler: the constructor's code, written out.
_code' :: DatatypeInfo -> Word8
_code' (ConstructorInfo { _code = c }) = c
_code' (ConstructorCount {}) = error "No match in record selector _code"
HS

# ---- SafeSemaphore --------------------------------------------------------
ss = 'external-packages/vendored/SafeSemaphore/src/Control/Concurrent/FairRWLock.hs'
primed.call(ss)
after(File.join(R, ss), "data LockKind = ReaderKind { unRK :: TSet }\n              | WriterKind { unWK :: ThreadId }\n  deriving (Eq,Ord,Show)\n", <<-'HS')

-- A selector of a field that the other kind lacks is an error in this
-- compiler: the two kinds' payloads, written out.
unRK' :: LockKind -> TSet
unRK' (ReaderKind s) = s
unRK' (WriterKind _) = error "No match in record selector unRK"

unWK' :: LockKind -> ThreadId
unWK' (WriterKind t) = t
unWK' (ReaderKind _) = error "No match in record selector unWK"
HS

# ---- cmdargs --------------------------------------------------------------
primed.call('external-packages/vendored/cmdargs/System/Console/CmdArgs/Implicit/Global.hs')
loc = 'external-packages/vendored/cmdargs/System/Console/CmdArgs/Implicit/Local.hs'
primed.call(loc)
edit(File.join(R, loc), [
  ["    Prog_(..), Builtin_(..), Mode_(..), Flag_(..), Fixup(..), isFlag_,\n",
   "    Prog_(..), Builtin_(..), Mode_(..), Flag_(..), Fixup(..), isFlag_,\n" \
   "    flagField', flagFlag', flagExplicit', flagGroup', flagEnum',\n" \
   "    flagArg_', flagArgPos', flagArgOpt',\n"],
  ["        ,flagFixup :: Fixup\n        }\n      deriving Show\n",
   "        ,flagFixup :: Fixup\n        }\n      deriving Show\n" \
   "\n" \
   "-- A selector of a field that the other constructor lacks is an error in\n" \
   "-- this compiler: the fields of a flag and of an argument, written out.\n" \
   "flagField' :: Flag_ -> String\n" \
   "flagField' Flag_{flagField = x} = x\n" \
   "flagField' _ = error \"No match in record selector flagField\"\n" \
   "\n" \
   "flagFlag' :: Flag_ -> Flag (CmdArgs Any)\n" \
   "flagFlag' Flag_{flagFlag = x} = x\n" \
   "flagFlag' _ = error \"No match in record selector flagFlag\"\n" \
   "\n" \
   "flagExplicit' :: Flag_ -> Bool\n" \
   "flagExplicit' Flag_{flagExplicit = x} = x\n" \
   "flagExplicit' _ = error \"No match in record selector flagExplicit\"\n" \
   "\n" \
   "flagGroup' :: Flag_ -> Maybe String\n" \
   "flagGroup' Flag_{flagGroup = x} = x\n" \
   "flagGroup' _ = error \"No match in record selector flagGroup\"\n" \
   "\n" \
   "flagEnum' :: Flag_ -> Maybe String\n" \
   "flagEnum' Flag_{flagEnum = x} = x\n" \
   "flagEnum' _ = error \"No match in record selector flagEnum\"\n" \
   "\n" \
   "flagArg_' :: Flag_ -> Arg (CmdArgs Any)\n" \
   "flagArg_' Arg_{flagArg_ = x} = x\n" \
   "flagArg_' _ = error \"No match in record selector flagArg_\"\n" \
   "\n" \
   "flagArgPos' :: Flag_ -> Maybe Int\n" \
   "flagArgPos' Arg_{flagArgPos = x} = x\n" \
   "flagArgPos' _ = error \"No match in record selector flagArgPos\"\n" \
   "\n" \
   "flagArgOpt' :: Flag_ -> Maybe String\n" \
   "flagArgOpt' Arg_{flagArgOpt = x} = x\n" \
   "flagArgOpt' _ = error \"No match in record selector flagArgOpt\"\n"]
])

# ---- yesod-form -----------------------------------------------------------
yf = 'external-packages/vendored/yesod-form/Yesod/Form/Fields.hs'
primed.call(yf)
edit(File.join(R, yf), [
  ["import qualified Prelude (Foldable(null))\n", "import qualified Prelude (Foldable(null))\nimport Prelude (error)\n"],
  ["    , olReadExternalGrouped :: Text -> Maybe a -- ^ A function mapping from the form's value ('optionExternalValue') to the selected Haskell value ('optionInternalValue').\n    }\n",
   "    , olReadExternalGrouped :: Text -> Maybe a -- ^ A function mapping from the form's value ('optionExternalValue') to the selected Haskell value ('optionInternalValue').\n    }\n" \
   "\n" \
   "-- A selector of a field that the grouped list lacks is an error in this\n" \
   "-- compiler: the ungrouped list's fields, written out.\n" \
   "olOptions' :: OptionList a -> [Option a]\n" \
   "olOptions' (OptionList { olOptions = os }) = os\n" \
   "olOptions' (OptionListGrouped {}) = error \"No match in record selector olOptions\"\n" \
   "\n" \
   "olReadExternal' :: OptionList a -> Text -> Maybe a\n" \
   "olReadExternal' (OptionList { olReadExternal = f }) = f\n" \
   "olReadExternal' (OptionListGrouped {}) = error \"No match in record selector olReadExternal\"\n"]
])

# ---- git-annex ------------------------------------------------------------
dd = 'external-packages/vendored/git-annex/Command/DiffDriver.hs'
primed.call(dd)
edit(File.join(R, dd), [
  ["import System.IO (FilePath)\n", "import System.IO (FilePath)\nimport Prelude (error)\n"],
  ["\t| UnmergedReq\n\t\t{ rPath :: FilePath\n\t\t}\n",
   "\t| UnmergedReq\n\t\t{ rPath :: FilePath\n\t\t}\n" \
   "\n" \
   "{- A selector of a field that an unmerged request lacks is an error in\n" \
   " - this compiler: the merged request's files and modes, written out. -}\n" \
   "rOldFile' :: Req -> FilePath\n" \
   "rOldFile' (Req { rOldFile = f }) = f\n" \
   "rOldFile' (UnmergedReq {}) = error \"No match in record selector rOldFile\"\n" \
   "\n" \
   "rOldMode' :: Req -> String\n" \
   "rOldMode' (Req { rOldMode = m }) = m\n" \
   "rOldMode' (UnmergedReq {}) = error \"No match in record selector rOldMode\"\n" \
   "\n" \
   "rNewFile' :: Req -> FilePath\n" \
   "rNewFile' (Req { rNewFile = f }) = f\n" \
   "rNewFile' (UnmergedReq {}) = error \"No match in record selector rNewFile\"\n" \
   "\n" \
   "rNewMode' :: Req -> String\n" \
   "rNewMode' (Req { rNewMode = m }) = m\n" \
   "rNewMode' (UnmergedReq {}) = error \"No match in record selector rNewMode\"\n"]
])
im = 'external-packages/vendored/git-annex/Annex/Import.hs'
primed.call(im)
edit(File.join(R, im), [
  ["\tfilterunwantedchunked dbhandle c = ImportableContentsChunked\n",
   "\t-- A selector of a field that the complete contents lack is an error\n" \
   "\t-- in this compiler: the chunked contents' fields, written out.\n" \
   "\timportableContentsChunk' (ImportableContentsChunked { importableContentsChunk = c }) = c\n" \
   "\timportableContentsChunk' (ImportableContentsComplete _) = error \"No match in record selector importableContentsChunk\"\n" \
   "\timportableHistoryComplete' (ImportableContentsChunked { importableHistoryComplete = h }) = h\n" \
   "\timportableHistoryComplete' (ImportableContentsComplete _) = error \"No match in record selector importableHistoryComplete\"\n" \
   "\n" \
   "\tfilterunwantedchunked dbhandle c = ImportableContentsChunked\n"]
])
cm = 'external-packages/vendored/git-annex/Assistant/Threads/Committer.hs'
primed.call(cm)
edit(File.join(R, cm), [
  ["import Prelude (Integral(div), Num((*), (-)), RealFrac(truncate),\n                fromIntegral)\n",
   "import Prelude (Integral(div), Num((*), (-)), RealFrac(truncate),\n                fromIntegral)\nimport Prelude (error)\n"]
])
append(File.join(R, cm), <<-'HS')

{- A selector of a field that only an in-process add has is an error in
 - this compiler: its locked-down state, written out. -}
lockedDown' (InProcessAddChange { lockedDown = l }) = l
lockedDown' _ = error "No match in record selector lockedDown"
HS
cr = 'external-packages/vendored/git-annex/Git/CurrentRepo.hs'
primed.call(cr)
edit(File.join(R, cr), [["import Data.Eq (Eq((==)))\n", "import Data.Eq (Eq((==)))\nimport Prelude (error)\n"]])
append(File.join(R, cr), <<-'HS')

{- A selector of a field that only a local repository location has is an
 - error in this compiler: its git directory and work tree, written out. -}
gitdir' (Local { gitdir = d }) = d
gitdir' _ = error "No match in record selector gitdir"

worktree' (Local { worktree = w }) = w
worktree' _ = error "No match in record selector worktree"
HS
st = 'external-packages/vendored/git-annex/P2P/Http/State.hs'
primed.call(st)
edit(File.join(R, st), [
  ["import Prelude (Integer, Num((-)), fromIntegral)\n", "import Prelude (Integer, Num((-)), fromIntegral)\nimport Prelude (error)\n"],
  ["\t| CannotServeRequests\n",
   "\t| CannotServeRequests\n" \
   "\n" \
   "{- A selector of a field that the mode of a server that cannot serve\n" \
   " - requests lacks is an error in this compiler: the flag, written out. -}\n" \
   "authenticationAllowed' :: ServerMode -> Bool\n" \
   "authenticationAllowed' (ServerMode { authenticationAllowed = b }) = b\n" \
   "authenticationAllowed' CannotServeRequests = error \"No match in record selector authenticationAllowed\"\n"]
])
rl = 'external-packages/vendored/git-annex/Assistant/WebApp/RepoList.hs'
special.call(rl)
edit(File.join(R, rl), [
  ["import Prelude (Num((+), (-)))\n", "import Prelude (Num((+), (-)))\nimport Prelude (error)\n"],
  ["\t| UnwantedRepoActions\n\t\t{ setupRepoLink :: Route WebApp }\n",
   "\t| UnwantedRepoActions\n\t\t{ setupRepoLink :: Route WebApp }\n" \
   "\n" \
   "{- A selector of a field that only the syncing and not-syncing actions\n" \
   " - have is an error in this compiler, in the repolist template too: the\n" \
   " - sync toggle link, written out. -}\n" \
   "syncToggleLink' :: Actions -> Route WebApp\n" \
   "syncToggleLink' (SyncingRepoActions { syncToggleLink = l }) = l\n" \
   "syncToggleLink' (NotSyncingRepoActions { syncToggleLink = l }) = l\n" \
   "syncToggleLink' _ = error \"No match in record selector syncToggleLink\"\n"]
])
edit(File.join(E, 'vendored/git-annex/templates/repolist.hamlet'),
     [['<a href="@{syncToggleLink actions}">', '<a href="@{syncToggleLink\' actions}">']])
df = 'external-packages/vendored/git-annex/Types/Difference.hs'
special.call(df)
edit(File.join(R, df), [
  ["import Data.List (all, filter, map)\nimport Data.Tuple (snd)\nimport Data.Bool (Bool(False, True), (||))\n",
   "import Data.List (filter, map)\nimport Data.Tuple (fst, snd)\nimport Data.Bool (Bool(False, True), (&&), (||))\n"],
  ["\ta == b = all (\\f -> f a == f b)\n\t\t[ objectHashLower\n\t\t, oneLevelObjectHash\n\t\t, oneLevelBranchHash\n\t\t, simulation\n\t\t]\n",
   "\ta == b = objectHashLower a == objectHashLower b\n" \
   "\t\t&& oneLevelObjectHash a == oneLevelObjectHash b\n" \
   "\t\t&& oneLevelBranchHash a == oneLevelBranchHash b\n" \
   "\t\t&& simulation a == simulation b\n"],
  ["\tfilter (\\(f, _) -> f d)\n\t\t[ (objectHashLower, ObjectHashLower)\n\t\t, (oneLevelObjectHash, OneLevelObjectHash)\n\t\t, (oneLevelBranchHash, OneLevelBranchHash)\n\t\t, (simulation, Simulation)\n\t\t]\n",
   "\tfilter fst\n\t\t[ (objectHashLower d, ObjectHashLower)\n\t\t, (oneLevelObjectHash d, OneLevelObjectHash)\n\t\t, (oneLevelBranchHash d, OneLevelBranchHash)\n\t\t, (simulation d, Simulation)\n\t\t]\n"]
])

# ---- happstack ------------------------------------------------------------
ht = 'external-packages/vendored/happstack-server/src/Happstack/Server/Internal/Types.hs'
primed.call(ht)
append(File.join(R, ht), <<-'HS')

-- A selector of a field that a file response lacks is an error in this
-- compiler: the body of an in-memory response, written out.
rsBody' :: Response -> L.ByteString
rsBody' (Response { rsBody = b }) = b
rsBody' (SendFile {}) = error "No match in record selector rsBody"
HS
hv = 'external-packages/vendored/happstack-server/src/Happstack/Server/Validation.hs'
primed.call(hv)
edit(File.join(R, hv), [["import Prelude (Integer)\n", "import Prelude (Integer)\nimport Prelude (error)\n"]])
append(File.join(R, hv), <<-'HS')

-- A selector of a field that a file response lacks is an error in this
-- compiler: the body of an in-memory response, written out.
rsBody' :: Response -> L.ByteString
rsBody' (Response { rsBody = b }) = b
rsBody' (SendFile {}) = error "No match in record selector rsBody"
HS
hs = 'external-packages/vendored/happstack-server/tests/Happstack/Server/Tests.hs'
primed.call(hs)
append(File.join(R, hs), <<-'HS')

-- A selector of a field that the other kind of response lacks is an error
-- in this compiler: the body and the file path, written out.
rsBody' :: Response -> L.ByteString
rsBody' (Response { rsBody = b }) = b
rsBody' (SendFile {}) = error "No match in record selector rsBody"

sfFilePath' :: Response -> String
sfFilePath' (SendFile { sfFilePath = p }) = p
sfFilePath' (Response {}) = error "No match in record selector sfFilePath"
HS
hf = 'external-packages/vendored/happstack-fastcgi/src/Happstack/Server/FastCGI.hs'
primed.call(hf)
append(File.join(R, hf), <<-'HS')

-- A selector of a field that a file response lacks is an error in this
-- compiler: the body of an in-memory response, written out.
rsBody' :: Response -> BS.ByteString
rsBody' (Response { rsBody = b }) = b
rsBody' (SendFile {}) = error "No match in record selector rsBody"
HS

# ---- conduit-extra ---------------------------------------------------------
ce = 'external-packages/vendored/conduit-extra/test/Data/Conduit/AttoparsecSpec.hs'
primed.call(ce)
append(File.join(R, ce), <<-'HS')

-- A selector of a field that a divergent parser's error lacks is an error
-- in this compiler: the parse error's position, written out.
errorPosition' :: ParseError -> Position
errorPosition' (ParseError { errorPosition = p }) = p
errorPosition' DivergentParser = error "No match in record selector errorPosition"
HS

# ---- xmlhtml ----------------------------------------------------------------
xt = 'external-packages/xmlhtml/test/src/Text/XmlHtml/DocumentTests.hs'
primed.call(xt)
edit(File.join(R, xt), [
  ["import Prelude (fromInteger)\n", "import Prelude (fromInteger)\nimport Prelude (error)\n"],
  ["    let elm = Element  \"foo\" [] []\n    let txt = TextNode \"\"\n    let cmt = Comment  \"\"\n",
   "    let elm = Element  \"foo\" [] []\n"],
  ["    assertBool  \"txt tag\"   $ isBottom (elementTag      txt)\n" \
   "    assertBool  \"txt attr\"  $ isBottom (elementAttrs    txt)\n" \
   "    assertBool  \"txt child\" $ isBottom (elementChildren txt)\n" \
   "    assertBool  \"cmt tag\"   $ isBottom (elementTag      cmt)\n" \
   "    assertBool  \"cmt attr\"  $ isBottom (elementAttrs    cmt)\n" \
   "    assertBool  \"cmt child\" $ isBottom (elementChildren cmt)\n", '']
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
