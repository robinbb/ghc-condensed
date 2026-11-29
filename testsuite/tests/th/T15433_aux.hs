{-# LANGUAGE TemplateHaskell #-}

module T15433_aux ( wild ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH.Syntax
  ( Q, Type )

wild :: Q Type
wild = [t| _ |]
