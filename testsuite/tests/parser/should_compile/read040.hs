-- A type signature on the LHS of a do-stmt was a parse
-- error in 6.4.2, but ok thereafter

module ShouldCompile where

import Control.Monad ((>>=))

import Data.Bool (Bool(True))
import Control.Monad (Monad(return))

f () = do { x :: Bool <- return True
          ; return x }
