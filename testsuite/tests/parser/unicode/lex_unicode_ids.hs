-- Regression tests for unicode identifiers

{-# LANGUAGE TemplateHaskellQuotes #-}

module ShouldCompile where

import Prelude

ƞ = 1
eta = 'ƞ

data Ʊ
upsilon = ''Ʊ
