{-# LANGUAGE TypeFamilies #-}
module A2 where
import Data.Bool (Bool)
import Data.Int (Int)
type family F a
type instance F Int = Bool
