{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE DerivingVia #-}
module DerivingViaFail4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a b where
  c :: a -> b -> Bool

instance C a a where
  c _ _ = True

newtype F1 = F1 Int
  deriving Eq via Char

newtype F2 b = MkF2 b
  deriving (C a) via forall a. a
