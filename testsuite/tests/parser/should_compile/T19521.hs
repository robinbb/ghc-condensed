{-# LANGUAGE OverloadedRecordDot #-}

module T19521 where

import Data.Int (Int)

data Foo =
  Foo {
    val :: Int,
    fun :: Int -> Int
  }

apply :: Foo -> Int
apply foo = foo.fun foo.val
