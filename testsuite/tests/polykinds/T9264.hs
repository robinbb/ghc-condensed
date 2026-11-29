{-# LANGUAGE TypeFamilies #-}
module T9264 where

import Data.Int (Int)

class C (a :: k) where
   type F (a :: k)
   type F (a :: k) = Int
