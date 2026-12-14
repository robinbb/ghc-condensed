-- This program must be called with GHC's libdir as the single command line
-- argument.
module Main where

import Control.Monad (fail, (>>=), (>>))

import Data.List (map, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(True))
import Data.Function (($))
import Control.Monad (Monad(return))
import Text.Show (Show(show))

-- import Data.Generics
import Data.List (intercalate)
import System.IO
import GHC
import GHC.Driver.Ppr
import GHC.Unit.Types (GenUnit(..), Definite(..))
import GHC.Utils.Monad
import System.Environment( getArgs )

main::IO()
main = do
        [libdir] <- getArgs
        testOneFile libdir "LiteralsTest"

testOneFile libdir fileName = do
    t <- runGhc (Just libdir) $ do
        dflags <- getSessionDynFlags
        setSessionDynFlags dflags
        let mn =mkModuleName fileName
            m  =mkModule (RealUnit (Definite (homeUnitId_ dflags))) mn
        addTarget Target { targetId = TargetModule mn
                         , targetAllowObjCode = True
                         , targetUnitId = homeUnitId_ dflags
                         , targetContents = Nothing }
        _ <- load LoadAllTargets
        modSum <- getModSummary m
        toks <- liftIO $ getRichTokenStream modSum
        return toks

    putStrLn (intercalate "\n" [showToks t])

showToks ts = intercalate ",\n\n"
            $ map (\((L p t),s) ->
                         "(" ++ pp p ++ "," ++ show t ++ ",[" ++ s ++ "])") ts

pp a = showPprUnsafe a
