{-# LANGUAGE Haskell2010 #-}

module T4087 where

data Equal a b where
     Equal :: Equal a a
