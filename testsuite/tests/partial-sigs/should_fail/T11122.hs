{-# LANGUAGE PartialTypeSignatures #-}

module T11122 where

import Prelude

data Parser a

instance Functor Parser where
  fmap = undefined

many _ = undefined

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
