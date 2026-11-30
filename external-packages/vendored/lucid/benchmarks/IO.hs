{-# LANGUAGE OverloadedStrings #-}
module Main where

import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Data.List (elem, (++))
import Data.Bool (otherwise)
import Data.Function (($))
import Control.Monad (Monad(return))
import Control.Applicative (Applicative)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Num((+)))

import Lucid
import Criterion.Main
import Control.Applicative (Applicative)
import Control.Monad (replicateM_)
import qualified Data.Text.Lazy as LT
import Control.Monad.Trans.Reader (runReader)
import Data.Functor.Identity (runIdentity)

lotsOfDivs :: (Applicative m, Monad m) => Int -> HtmlT m ()
lotsOfDivs n = body_
  $ replicateM_ n
  $ div_ "hello world!"

main :: IO ()
main = defaultMain
    [ bench "renderText"            $ nf (renderText  . lotsOfDivs) size
    , bench "renderTextT Identity"  $ nf (runIdentity . renderTextT . lotsOfDivs) size
    , bench "renderTextT Reader"    $ nf (\(r, s) -> flip runReader r . renderTextT . lotsOfDivs $ s) ((), size)
    , bench "renderTextT IO"        $ nfIO (renderTextT (lotsOfDivs size) :: IO LT.Text)
    ]
  where
    size = 10000
