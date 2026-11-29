{-# LANGUAGE TypeFamilies, ExistentialQuantification #-}

module T7156 where

import Prelude (type (~))

data T a = (a ~ ()) => T

f :: T a -> a
f T = ()
