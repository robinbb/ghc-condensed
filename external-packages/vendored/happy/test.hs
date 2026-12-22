-- Runs tests/Makefile with the happy cabal puts on the PATH and the ghc
-- check.rb puts there (the sdist leaves upstream's driver out; this is
-- alex's, whose test suite runs the same way).
import Control.Monad (Monad((>>=)))
import System.Process (system)
import System.Exit (exitWith)

main = system "make -k -C tests clean all" >>= exitWith
