{-# LANGUAGE LinearTypes #-}
module LinearKind3 where -- T18780

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import GHC.Types

type K = Type %1 -> Type
data T :: K
