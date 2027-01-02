{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
-- Transparent pattern synonyms defined through others of the same module,
-- to a depth of three. Every match below is total with no COMPLETE pragma,
-- and each was an error while the checker lost the outermost synonym's
-- definition, which kept a type variable of an inner one.
module TransparentPatSyn12 where

import Prelude
import Data.Kind (Type)

data T x = MkT x | NoT

pattern A x <- MkT x
pattern B x <- MkT (A x)
pattern C x <- MkT (B x)

three :: T (T (T Int)) -> Int
three (C n)           = n
three (MkT (MkT NoT)) = 2
three (MkT NoT)       = 1
three NoT             = 0

-- The type of the argument decides which constructors can match it: GB
-- cannot, at Int
data G :: Type -> Type where
  GI :: G Int
  GB :: G Bool

typed :: T (T (T (G Int))) -> Int
typed (C GI)          = 3
typed (MkT (MkT NoT)) = 2
typed (MkT NoT)       = 1
typed NoT             = 0

-- Two synonyms side by side, each at a type of its own
newtype N x = MkN x

pattern D x <- MkN x
pattern E x <- MkN (D x)
pattern P x y <- (D x, E y)

pair :: (N Int, N (N Bool)) -> (Int, Bool)
pair (P n b) = (n, b)

-- Through a view, whose result type mentions the variable, under a signature
data View x = Full x | None

view :: T x -> View x
view (MkT x) = Full x
view NoT     = None

pattern V :: x -> T x
pattern V x <- (view -> Full x)

pattern W :: T x
pattern W <- (view -> None)

pattern VV x <- V (V x)
pattern VW   <- V W

views :: T (T Int) -> Int
views (VV n) = n
views VW     = 1
views W      = 0
