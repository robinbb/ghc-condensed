module Main
       ( main -- :: IO ()
       ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import           Control.Monad
import           Data.Monoid
import           Language.Haskell.HLint
import           System.Environment
import           System.Exit

main :: IO ()
main = do
    args <- getArgs
    hints <- hlint $ [ "src", "benchmarks", "tests"
                     , "--cpp-define=HLINT"
                     , "--cpp-file=dist/build/autogen/cabal_macros.h"
                     ] `mappend` args
    unless (null hints) exitFailure
