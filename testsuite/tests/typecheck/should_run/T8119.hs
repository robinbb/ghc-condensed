{-# LANGUAGE TypeFamilies #-}
import Data.Function (id)
import Data.Int (Int)
import Prelude (type (~))
class Test a where test :: a
instance (a ~ Int, b ~ Int) => Test (a -> b) where test = id
