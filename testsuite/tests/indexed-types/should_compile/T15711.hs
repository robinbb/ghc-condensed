{-# LANGUAGE TypeFamilies #-}

module Bug where

import Data.Maybe (Maybe)

class C a where
  type F (x :: Maybe a)
