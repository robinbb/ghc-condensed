{-# LANGUAGE GHC2021 #-}
module T10770a where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (print)

import Data.Typeable

main = print $ foo $ Just ()

foo :: Typeable (t a) => t a -> String
foo x = let k = show $ typeOf x in k
