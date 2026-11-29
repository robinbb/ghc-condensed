{-# LANGUAGE Haskell2010 #-}
module DeprecatedFunction3 where



import Prelude

foo = 23
{-# DEPRECATED foo "use bar instead" #-}
