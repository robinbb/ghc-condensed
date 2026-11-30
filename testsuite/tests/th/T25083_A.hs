{-# LANGUAGE TemplateHaskell, QuasiQuotes #-}
module T25083_A where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (length)
import Data.Function ((.))
import Control.Monad ((=<<))
import Text.Show (Show)
import Prelude (Integer, Integral(toInteger))

import Control.Concurrent
import Language.Haskell.TH

ta :: Integer
ta =
  $(do runIO (threadDelay 100000)
       litE . integerL . toInteger . length =<< reifyInstances ''Show [])
