import Control.Monad (Monad((>>=)))
import System.Process (system)
import System.Exit (exitWith)

main = system "make -k -C tests clean-debug tests-debug" >>= exitWith
