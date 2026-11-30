{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeOperators #-}
module Bug825 where

import GHC.Records (getField)

import Prelude

data a :~: b
data (:~~:) a b
