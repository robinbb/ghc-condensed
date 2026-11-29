{-# LANGUAGE TypeFamilies #-}
module T5306a( F(..) ) where
import Data.Bool (Bool)
import T5306b

data instance F Bool = FBool
