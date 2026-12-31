{-# LANGUAGE DeriveGeneric #-}
module T9630 where
import Prelude
import T9630a
import GHC.Generics

data T = T () () () ()
          ()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
          ()()()()()()()()()()()()()()()()
  deriving Generic

instance Serialize T where
  get = to <$> gGet
  put = gPut . from
