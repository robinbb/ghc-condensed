{-# LANGUAGE GADTs, LinearTypes, EmptyCase #-}
module LinearBottomMult where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Check that _|_ * Many is not a subusage of One
--
data Void
data U a where U :: a -> U a

elim :: U a %1 -> ()
elim (U _) = ()

f :: a %1 -> ()
f _x = elim (U (\(a :: Void) -> case a of {}))
