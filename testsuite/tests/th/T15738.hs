{-# LANGUAGE QuantifiedConstraints #-}
{-# LANGUAGE TemplateHaskell #-}
module T15738 where

import Control.Monad ((>>), (>>=))

import Data.Bool (Bool)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq((==)))

import Language.Haskell.TH
import System.IO

data Foo x = MkFoo x

$(do d <- [d| f :: (forall a. Eq (Foo a)) => Foo x -> Foo x -> Bool
              f = (==) |]
     runIO $ hPutStrLn stderr $ pprint d
     pure d)
