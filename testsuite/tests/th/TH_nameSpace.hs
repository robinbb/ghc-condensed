{-# LANGUAGE TemplateHaskell #-}
module Main where

import Data.Function ((.))
import Control.Monad (mapM_)
import System.IO (IO, print)
import qualified Prelude (id)

import Data.Maybe (Maybe(..))
import Data.Ord (Ord)
import Language.Haskell.TH (mkName, nameSpace)

main :: IO ()
main = mapM_ (print . nameSpace)
             [ 'Prelude.id
             , mkName "id"
             , 'Data.Maybe.Just
             , ''Data.Maybe.Maybe
             , ''Data.Ord.Ord
             ]
