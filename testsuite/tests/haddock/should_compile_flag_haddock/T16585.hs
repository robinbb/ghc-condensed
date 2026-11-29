{-# LANGUAGE GADTs #-}
module T16585 where
import Data.Int (Int)
data F a where
  X :: !Int -- ^ comment
    -> F Int

