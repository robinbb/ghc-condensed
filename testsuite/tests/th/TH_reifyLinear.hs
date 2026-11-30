{-# LANGUAGE LinearTypes #-}
module TH_reifyLinear where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)

import Language.Haskell.TH
import System.IO

type T = Int %1 -> Int

$(
    do x <- reify ''T
       runIO $ hPutStrLn stderr $ pprint x
       return []
 )
