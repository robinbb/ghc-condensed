{-# LANGUAGE TypeFamilies #-}
module T14396b where
import Data.Bool (Bool)
import Data.Int (Int)
import T14396f
type instance F Bool = Int
