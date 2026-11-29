{-# LANGUAGE TypeFamilies #-}
module C where
import Data.Bool (Bool)
import A
data C
type instance F (a,C) = Bool
