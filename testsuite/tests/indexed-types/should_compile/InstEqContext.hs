{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module InstEqContext  where


import Prelude

{- encoding of
 -      class C a | -> a
 -}
class a ~ Int => C a

instance C Int

unC :: (C a) => a -> Int
unC _ = undefined

test :: Int
test = unC undefined
