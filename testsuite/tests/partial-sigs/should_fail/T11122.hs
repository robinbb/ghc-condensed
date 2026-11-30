{-# LANGUAGE PartialTypeSignatures #-}

module T11122 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Functor (Functor(fmap), (<$>))
import Data.Int (Int)
import Text.Read (read)
import Text.Show (Show)
import System.IO (IO)
import Prelude (undefined)

data Parser a

instance Functor Parser where
  fmap = undefined

many p = undefined

digit = undefined

parseTest = undefined

--------------------------------------------

parser :: Parser _
--parser :: Parser Int
parser = read <$> many digit

data Wrapper = Wrapper Int deriving Show

wrapperParser = Wrapper <$> parser

main :: IO ()
main = parseTest wrapperParser "0"
