{-# LANGUAGE Haskell2010 #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a = MkT

class C a b where
  op :: T a -> T b -> Bool

-- Repeated type variable in an instance constraint
-- should require UndecidableInstances
instance C a a => Eq (T a) where
  (==) = op
