{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeOperators #-}
module Bug825 where

import Prelude

data a :~: b
data (:~~:) a b
