{-# LANGUAGE TypeFamilies #-}

module T13092c_1 where

import Data.Int (Int)

type family F a
type instance F Int = ()
