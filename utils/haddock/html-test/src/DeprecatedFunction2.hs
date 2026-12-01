{-# LANGUAGE Haskell2010 #-}
module DeprecatedFunction2 where


import Prelude

foo :: Int
foo = 23
{-# DEPRECATED foo "use bar instead" #-}
