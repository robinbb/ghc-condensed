module Main where
import Data.Bool (Bool(False, True))
import Control.Monad (Monad((>>=)))
import System.IO (print)
import T3983_Foo
import T3983_Bar

main = catchX (foo False True) >>= print