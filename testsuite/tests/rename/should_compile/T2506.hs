-- #2506

module ShouldCompile where
import Data.Bool (Bool(True))
import Control.Exception (assert)

foo = True `assert` ()
