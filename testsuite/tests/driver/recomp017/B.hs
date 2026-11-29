{-# LANGUAGE TypeFamilies #-}
module B where
import Data.Function (id)
import A
data B
type instance F (B,b) = ()
b :: () -> F (B,b)
b = id
