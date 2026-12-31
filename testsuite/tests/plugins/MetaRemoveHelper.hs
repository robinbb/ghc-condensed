module MetaRemoveHelper where

import Prelude

import Language.Haskell.TH

clear :: Q [Dec] -> Q [Dec]
clear _ = return []
