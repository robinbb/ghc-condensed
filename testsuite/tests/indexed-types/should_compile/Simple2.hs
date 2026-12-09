{-# LANGUAGE TypeFamilies #-}

module ShouldCompile where

import Data.Eq ((==))
import Prelude (fromInteger, fromRational)
import Prelude (error)

import Data.Bool (Bool(False, True))
import Data.Char (Char)
import Data.Int (Int)
import Prelude (Float, undefined)

class C3 a where
  data S3  a            -- kind is optional
  data S3n a            -- kind is optional
  foo3  :: a -> S3 a
  foo3n :: a -> S3n a
  bar3  :: S3 a -> a
  bar3n :: S3n a -> a

instance C3 Int where
  data    S3  Int  = D3Int
  newtype S3n Int  = D3Intn ()
  foo3  _          = D3Int
  foo3n _          = D3Intn ()
  bar3  D3Int      = 1
  bar3n (D3Intn _) = 1

instance C3 Char where
  data S3 Char = D3Char
  data S3n Char = D3Charn
  foo3 _       = D3Char
  foo3n = error "foo3n: not implemented"
  bar3 D3Char  = 'c'
  bar3n = error "bar3n: not implemented"

bar3' :: S3 Char -> Char
bar3' D3Char = 'a'

instance C3 Bool where
  data S3 Bool = S3_1 | S3_2
  data S3n Bool = D3Booln
  foo3 False = S3_1
  foo3 True  = S3_2
  foo3n = error "foo3n: not implemented"
  bar3 S3_1 = False
  bar3 S3_2 = True
  bar3n = error "bar3n: not implemented"

-- An omitted AT is an error, as an omitted method is: this instance
-- defines them with constructors nothing uses.
instance C3 Float where
  data S3 Float = D3Float
  data S3n Float = D3Floatn
  foo3 1.0 = undefined
  foo3 _ = error "foo3: unexpected argument"
  foo3n = error "foo3n: not implemented"
  bar3 _   = 1.0
  bar3n = error "bar3n: not implemented"
