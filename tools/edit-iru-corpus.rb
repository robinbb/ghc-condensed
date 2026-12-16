#!/usr/bin/env ruby
# frozen_string_literal: true
# The corpus's record-update sites (the typecheck scan's 15, in the built
# copies): cmdargs's Flag_ updates after a match on Flag_ or as
# constructor applications in place of an update of `def`; shake's state
# lambdas matching Open; happstack-server's noContent matching Response;
# HTTP's connection updates matching the open connection (the cabal
# project's copy, the one built). The manifest's `patched` notes gain a
# hunk each, hledger-ui's for its three dropped pragmas. Exact
# replacements; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed/external-packages'
Dir.chdir(ROOT)
def rep(path, old, new)
  s = File.read(path)
  n = s.scan(old).size
  abort "#{path}: #{n} matches for #{old[0, 60].inspect}" unless n == 1
  File.write(path, s.sub(old) { new })
end
p = 'vendored/cmdargs/System/Console/CmdArgs/Implicit/Local.hs'
rep p, "withFlagArg x f = x{flagArg_ = f $ flagArg_' x}\nwithFlagFlag x f = x{flagFlag = f $ flagFlag' x}\n", <<-'NEW'
-- A record update that may fail is an error in this compiler: each update
-- below follows a match on the constructor that has the field, and a
-- flag's default is a constructor application, not an update of def.
withFlagArg x@Arg_{} f = x{flagArg_ = f $ flagArg_' x}
withFlagArg x _ = err "flag" $ show x
withFlagFlag x@Flag_{} f = x{flagFlag = f $ flagFlag' x}
withFlagFlag x _ = err "flag" $ show x
NEW
rep p, "flag_ name (Value x) = let (fix,flg) = value_ name x in [def{flagField=name, flagFlag=remap embed reembed flg, flagFixup=fix}]\n",
       "flag_ name (Value x) = let (fix,flg) = value_ name x in [Flag_{flagField=name, flagFlag=remap embed reembed flg, flagExplicit=def, flagGroup=def, flagEnum=def, flagFixup=fix}]\n"
rep p, "enum_ name (Value x) = [def{flagField=name, flagFlag = flagNone [] (fmap upd) \"\", flagEnum=Just $ ctor x}]\n",
       "enum_ name (Value x) = [Flag_{flagField=name, flagFlag = flagNone [] (fmap upd) \"\", flagExplicit=def, flagGroup=def, flagEnum=Just $ ctor x, flagFixup=def}]\n"
p = 'vendored/cmdargs/System/Console/CmdArgs/Implicit/Global.hs'
rep p, "        [if isFlag_ f && show (flagFlag' f) `elem` com then f{flagGroup = Just commonGroup} else f | f <- modeFlags_ m]}\n",
       "        [case f of {Flag_{} | show (flagFlag' f) `elem` com -> f{flagGroup = Just commonGroup}; _ -> f} | f <- modeFlags_ m]}\n        -- the update after a match on Flag_: a record update that may fail\n        -- is an error in this compiler (so below, and in Local)\n"
rep p, "          wrap x = def{flagFlag=x, flagExplicit=True, flagGroup=grp}\n",
       "          wrap x = Flag_{flagField=\"\", flagFlag=x, flagExplicit=True, flagGroup=grp, flagEnum=def, flagFixup=def}\n"
rep p, "changeBuiltin_ (Just b) x = [x{flagFlag=y, flagGroup = builtinGroup b `mplus` flagGroup' x}\n    | y <- changeBuiltin (Just b) $ flagFlag' x]\n",
       "changeBuiltin_ (Just b) x@Flag_{} = [x{flagFlag=y, flagGroup = builtinGroup b `mplus` flagGroup' x}\n    | y <- changeBuiltin (Just b) $ flagFlag' x]\nchangeBuiltin_ (Just _) x = error $ \"System.Console.CmdArgs.Implicit, unexpected flag: \" ++ show x\n"
rep p, "        toFlag xs x = x{flagFlag = (flagFlag' x){flagNames=xs}}\n",
       "        toFlag xs x@Flag_{} = x{flagFlag = (flagFlag' x){flagNames=xs}}\n        toFlag _ x = error $ \"System.Console.CmdArgs.Implicit, unexpected flag: \" ++ show x\n"
p = 'shake/src/Development/Shake/Database.hs'
rep p, "    withOpen use \"shakeOneShotDatabase\" (\\o -> o{openOneShot=True}) $ \\_ -> pure ()\n",
       "    -- the state matched before its update (here and in shakeRunDatabase): a\n    -- record update that may fail is an error in this compiler\n    withOpen use \"shakeOneShotDatabase\" (\\case o@Open{} -> o{openOneShot=True}; o -> o) $ \\_ -> pure ()\n"
rep p, "    withOpen use \"shakeRunDatabase\" (\\o -> o{openRequiresReset=True}) $ \\case Open{..} -> do\n",
       "    withOpen use \"shakeRunDatabase\" (\\case o@Open{} -> o{openRequiresReset=True}; o -> o) $ \\case Open{..} -> do\n"
p = 'vendored/happstack-server/src/Happstack/Server/Response.hs'
rep p, "noContent val = composeFilter (\\r -> noContentLength (r { rsCode = 204, rsBody = L.empty })) >> return val\n", <<-'NEW'
noContent val = composeFilter (\r -> noContentLength (noBody r)) >> return val
  where
    -- the response matched before its update: a record update that may
    -- fail is an error in this compiler, and a SendFile has no rsBody
    noBody r@Response{} = r { rsCode = 204, rsBody = L.empty }
    noBody _ = error "noContent: No match in record update"
NEW
p = 'projects/cabal/vendored/HTTP-4000.5.0/Network/TCP.hs'
rep p, "setStreamHooks h sh = modifyMVar_ (getRef h) (\\ c -> return c{connHooks=Just sh})\n",
       "setStreamHooks h sh = modifyMVar_ (getRef h) (\\ c -> return (onOpen c c{connHooks=Just sh}))\n"
rep p, "closeEOF c flg = modifyMVar_ (getRef c) (\\ co -> return co{connCloseEOF=flg})\n",
       "closeEOF c flg = modifyMVar_ (getRef c) (\\ co -> return (onOpen co co{connCloseEOF=flg}))\n"
rep p, "      modifyMVar_ (getRef ref) (\\ co -> return co{connInput=Just b})\n",
       "      modifyMVar_ (getRef ref) (\\ co -> return (onOpen co co{connInput=Just b}))\n"
rep p, "    modifyMVar_ (getRef ref) (\\ co -> return co{connInput=Just b1})\n",
       "    modifyMVar_ (getRef ref) (\\ co -> return (onOpen co co{connInput=Just b1}))\n"
puts 'corpus sites edited'
