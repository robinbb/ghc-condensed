{-# OPTIONS_HADDOCK not-home #-}
{-# LANGUAGE CPP #-}

-- | For compatibility across different versions of the @barbie@ package.
--
module Hedgehog.Internal.Barbie (
    FunctorB(..)
  , TraversableB(..)
  , Rec(..)
  ) where

-- Hide CPP in here instead of the State.hs file.

import           Data.Functor.Barbie (FunctorB(..), TraversableB(..), Rec(..))
