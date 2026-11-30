{-# LANGUAGE TemplateHaskell #-}
module T5037 where
import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Data.Int (Int)
import Language.Haskell.TH
import System.IO

$( do ds <- [d|  f :: Maybe Int -> Int
                 f Nothing = 3
                 f (Just x) = $(varE (mkName "x"))
            |]
      runIO $ (putStrLn (pprint ds) >> hFlush stdout)
      return ds )
