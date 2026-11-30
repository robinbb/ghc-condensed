{-# LANGUAGE CPP #-}

module Data.Generics.Uniplate.Internal.DataOnlyOperations where

import Data.List (map, (++))
import Data.Maybe (Maybe, maybe)
import Data.Tuple (fst, uncurry)
import Data.Function (id, ($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>=)), (=<<))
import Control.Applicative (Applicative)

#include "OperationsInc.hs"
