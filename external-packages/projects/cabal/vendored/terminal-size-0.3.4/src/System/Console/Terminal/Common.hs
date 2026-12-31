{-# LANGUAGE CPP #-}
{-# LANGUAGE DeriveFoldable #-}
{-# LANGUAGE DeriveFunctor #-}
{-# LANGUAGE DeriveTraversable #-}

#define LANGUAGE_DeriveGeneric
{-# LANGUAGE DeriveGeneric #-}

module System.Console.Terminal.Common
  ( Window(..)
  ) where

import Prelude

import Data.Data (Data)


#ifdef LANGUAGE_DeriveGeneric
import GHC.Generics
  ( Generic
  , Generic1
  )
#endif

-- | Terminal window width and height
data Window a = Window
  { height :: !a
  , width  :: !a
  } deriving
    ( Show, Eq, Read, Data, Foldable, Functor, Traversable
#ifdef LANGUAGE_DeriveGeneric
    , Generic
    , Generic1
#endif
    )
