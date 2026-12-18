{-# LANGUAGE CPP #-}
{-# LANGUAGE TemplateHaskell #-}

module T972 where

import Data.Int (Int)

import Lens.Micro.TH
import Data.Proxy

newtype Arc s = Arc { _unArc :: Int }

data Direction = Negative | Positive
data Dart s = Dart { _arc :: Arc s, _direction :: Direction }
$(makeLenses ''Dart)

data Fancy k (a :: k) = MkFancy { _unFancy1 :: k, _unFancy2 :: Proxy a }
$(makeLenses ''Fancy)
