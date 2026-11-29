{-# LANGUAGE GHC2021 #-}
{-# OPTIONS_GHC -Wmissing-deriving-strategies #-}

module T24955a () where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Int (Int)
import Text.Read (Read)
import Text.Show (Show)

-- Listing multiple classes which use different assumed strategies.
-- The suggested fixes should list:
--   deriving stock (Show, Read)
--   deriving newtype (Eq, Ord)
newtype N = N Int
  deriving (Show, Eq, Read, Ord)
