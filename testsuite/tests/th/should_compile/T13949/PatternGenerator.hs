module PatternGenerator where

import Data.Char (Char)
import Control.Monad (Monad(return))

import Tree ()
import Language.Haskell.TH

templateFoo :: Name -> [Char] -> DecsQ
templateFoo _ _ = return []
