{-# LANGUAGE LinearTypes #-}
module LinearKind2 where -- T18780

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import GHC.Types

data Two :: FUN One Type Type
