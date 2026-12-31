module PatternGenerator where

import Prelude

import Tree ()
import Language.Haskell.TH

templateFoo :: Name -> [Char] -> DecsQ
templateFoo _ _ = return []
