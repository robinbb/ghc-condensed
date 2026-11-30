{-# LANGUAGE TemplateHaskell, MagicHash, UnboxedTuples #-}

module T8954 where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))

import Language.Haskell.TH

$( do _ <- reify '(##)
      _ <- reify '(#,#)
      _ <- reify ''(##)
      _ <- reify ''(#,#)
      _ <- reify '()
      _ <- reify ''()
      _ <- reify '[]
      _ <- reify ''[]
      return [] )
