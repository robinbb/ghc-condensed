{-# LANGUAGE TypeFamilies #-}
-- Test #2851

module T2851 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)

import Data.Kind (Type)

type family F a :: Type

data D a = D (F a)
    deriving (Show)
