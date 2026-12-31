{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module InstEqContext  where


import Prelude

{- encoding of
 -      class C a | -> a
 - with extra indirection
 -}
class a ~ Int => D a
instance D Int

class D a => C a
instance C Int

unC :: (C a) => a -> Int
unC _ = undefined

test :: Int
test = unC undefined
