{-# LANGUAGE QuasiQuotes, TemplateHaskell #-}

module T19664 where

import Data.Function (($), (.))
import Data.Functor (Functor((<$)))
import Control.Monad ((=<<))
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)
import Prelude (undefined)

import Language.Haskell.TH

left = undefined

([] <$) $ runIO . print =<< [d|
  data Tree
    = Node { left :: Tree, right :: Tree }
    | Leaf { value :: Int }
    deriving Show
  |]
