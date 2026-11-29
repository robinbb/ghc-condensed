{-# LANGUAGE GADTs, TemplateHaskell #-}
module T13642 where

import Control.Monad (Monad((>>=)))
import Data.Int (Int)
import System.IO (IO, putStrLn)

import Data.Kind (Type)
import Language.Haskell.TH (stringE, pprint)

foo :: IO ()
foo = putStrLn $([d| data Foo :: forall a. a -> Type where MkFoo :: Foo Int |]
                 >>= \d -> stringE (pprint d))
