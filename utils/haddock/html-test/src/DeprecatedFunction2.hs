{-# LANGUAGE Haskell2010 #-}
module DeprecatedFunction2 where


import GHC.Records (getField)

import Prelude

foo :: Int
foo = 23
{-# DEPRECATED foo "use bar instead" #-}
