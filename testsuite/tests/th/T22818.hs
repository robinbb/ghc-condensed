{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeData #-}
module T22818 where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Applicative (Applicative(pure))

import Language.Haskell.TH
import System.IO

type data T = MkT

$(pure [])

$(do i <- reify ''MkT
     runIO $ do
       hPutStrLn stderr $ pprint i
       hFlush stderr
     pure [])
