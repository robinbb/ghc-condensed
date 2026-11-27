{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fwarn-unsafe -Werror #-}
module UnsafeInfered19 where

class C a where
  f :: a -> String

instance C a where
  f _ = "a"

