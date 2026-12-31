-- #2506

module ShouldCompile where
import Prelude
import Control.Exception (assert)

foo = True `assert` ()
