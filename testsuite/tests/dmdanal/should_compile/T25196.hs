{-# LANGUAGE TemplateHaskell #-}

module T25196 where

import Prelude

import T25196_aux

bar = $(gen 10000)
