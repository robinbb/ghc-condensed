{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fwarn-name-shadowing -fwarn-unused-binds #-}

-- #1972

module Temp where

import Data.String (String)
import Prelude (Num((+)))

import Data.List (mapAccumL)

data Data = Data {name :: String}

h :: a -> a
h name = name

f mapAccumL x = mapAccumL x

mapAccumL y = y

test x = a+b 
  where
    (a,b,_) = x

_m = Data.List.mapAccumL  -- the import is the test; an unused import is an error
