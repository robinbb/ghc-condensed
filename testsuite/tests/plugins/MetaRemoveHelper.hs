module MetaRemoveHelper where

import Control.Monad (Monad(return))

import Language.Haskell.TH

clear :: Q [Dec] -> Q [Dec]
clear _ = return []
