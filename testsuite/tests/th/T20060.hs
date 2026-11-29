{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -O2 #-}
module THBug where

import Data.List (concat)
import Data.Functor ((<$>))
import Control.Monad (mapM)
import Control.Applicative (Applicative(pure))

data A
data B

concat <$> mapM (\_ -> (pure []))
  [ ''A
  , ''B
  ]
