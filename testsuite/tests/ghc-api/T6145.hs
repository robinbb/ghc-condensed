{-# LANGUAGE PatternGuards #-}
{-# LANGUAGE ViewPatterns     #-}
{-# LANGUAGE TypeFamilies     #-}
module Main where

import Control.Monad (fail, (>>=), (>>))

import Data.List (filter, null)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True), not)
import Data.Function (($))
import Control.Monad (Monad(return))

import System.IO
import GHC
import GHC.Unit.Types (GenUnit(..), Definite(..))
import GHC.Utils.Monad
import GHC.Utils.Outputable
import System.Directory (removeFile)
import System.Environment( getArgs )

main::IO()
main = do
        let c="module Test where\nimport Prelude\ndata DataT=MkData {name :: String}\n"
        writeFile "Test.hs" c
        [libdir] <- getArgs
        ok<-    runGhc (Just libdir) $ do
                        dflags <- getSessionDynFlags
                        setSessionDynFlags dflags
                        let mn =mkModuleName "Test"
                            m  =mkModule (RealUnit (Definite (homeUnitId_ dflags))) mn
                        addTarget Target { targetId = TargetModule mn
                                         , targetAllowObjCode = True
                                         , targetUnitId = homeUnitId_ dflags
                                         , targetContents = Nothing}
                        load LoadAllTargets
                        modSum <- getModSummary m
                        p <- parseModule modSum
                        t <- typecheckModule StartAndKeepRunningTcMPlugins p
                        d <- desugarModule t
                        let ts=typecheckedSource d
--                        liftIO (putStr (showSDocDebug (ppr ts)))
                        let fs=filter isDataCon ts
                        return $ not $ null fs
        removeFile "Test.hs"
        print ok
    where
      isDataCon (L _ (XHsBindsLR (AbsBinds { abs_binds = bs })))
        = not (null (filter isDataCon bs))
      isDataCon (L l (f@FunBind {}))
        | (MG _ (L _ (m:_))) <- fun_matches f,
          ((L _ c@ConPat{}):_)<-hsLMatchPats m,
          (L l _) <- pat_con c
        = isGoodSrcSpan (locA l) -- Check that the source location is a good one
      isDataCon _
        = False
