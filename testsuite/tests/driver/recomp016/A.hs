{-# LANGUAGE TypeFamilies #-}
module A where
import Data.Bool (Bool)
import Data.Int (Int)
type family F a
type instance F Int = Bool
