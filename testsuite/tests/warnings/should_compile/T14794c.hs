{-# LANGUAGE PatternSynonyms #-}
{-# OPTIONS_GHC -Wmissing-signatures -Wmissing-exported-signatures #-}

module T14794c (testExported, data TestExported) where

import Data.Bool (Bool(True))

-- These should generate warnings:

testExported = True

testUnexported = True

-- These should not generate warnings:

pattern TestExported <- True

pattern TestUnexported <- True
