{-# LANGUAGE GADTs #-}
module T5858 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Tuple (fst)
import Data.Function ((.))
import Data.String (String)
import Text.Show (Show(show))
import Prelude (type (~))

class InferOverloaded a where
  infer :: a -> String

-- instance (t1 ~ String, t2 ~ String) => InferOverloaded (t1,t2) where
instance (t1 ~ String) => InferOverloaded (t1,t1) where
  infer = show . fst
  
foo = infer ([],[])
