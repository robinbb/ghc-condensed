{-# LANGUAGE TemplateHaskell, DefaultSignatures #-}

module T9064 where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.String (String)
import Text.Show (Show(show))

import Language.Haskell.TH
import System.IO

$( [d| class C a where
         foo :: a -> String
         default foo :: Show a => a -> String
         foo = show |] )

data Bar = Bar deriving Show
instance C Bar

x :: Bar -> String
x = foo

$( do info <- reify ''C
      runIO $ do
        putStrLn $ pprint info
        hFlush stdout
      return [] )
