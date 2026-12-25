{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}
module TransparentPatSyn03A (Wrap, data W, data V, T, data P, data Q, wrap) where

import Prelude (Int)

-- The constructors are not exported: only the synonyms' definitions,
-- carried by the interface file, tell the checker what they match.
newtype Wrap = MkWrap Int

pattern W :: Int -> Wrap
pattern W n <- MkWrap n

wrap :: Int -> Wrap
wrap = MkWrap

data T = A Int | B

pattern P :: Int -> T
pattern P n = A n

pattern Q :: T
pattern Q = B

-- A view pattern that cannot fail
pattern V :: Int -> Wrap
pattern V n <- (unwrap -> n)

unwrap :: Wrap -> Int
unwrap (MkWrap n) = n
