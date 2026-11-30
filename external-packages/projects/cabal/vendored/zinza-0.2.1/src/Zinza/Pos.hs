{-# LANGUAGE DeriveFoldable    #-}
{-# LANGUAGE DeriveFunctor     #-}
{-# LANGUAGE DeriveTraversable #-}
module Zinza.Pos where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Functor (Functor)
import Control.Applicative (Applicative)
import Data.Foldable (Foldable)
import Data.Traversable (Traversable)
import Data.Eq (Eq)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

-- | Location, line and column.
data Loc = Loc !Int !Int
  deriving (Eq, Show)

-- | /Unknown/ location.
zeroLoc :: Loc
zeroLoc = Loc 0 0

-- | Pretty-print location.
displayLoc :: Loc -> String
displayLoc (Loc l c) = show l ++ ":" ++ show c

-- | Located element.
data Located a = L {-# UNPACK #-} !Loc a
  deriving (Eq, Show, Functor, Foldable, Traversable)

-- | Some containers have location for each element.
class Traversable t => TraversableWithLoc t where
    traverseWithLoc :: Applicative f => (Loc -> a -> f b) -> t a -> f (t b)
