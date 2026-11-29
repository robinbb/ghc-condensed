{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# OPTIONS_GHC -Wall -Werror #-}
module Bug(P) where

import Data.Functor (Functor)
import Control.Monad (Monad)
import Control.Applicative (Applicative)
import System.IO (IO)

newtype P a = P (IO a) deriving (Functor, Applicative, Monad)

