{-# LANGUAGE PatternSynonyms #-}
{-# OPTIONS_GHC -Wmissing-exported-signatures #-}

module T14794b (testExported, data TestExported) where

import Prelude

-- These should generate warnings:

testExported = True

-- These should not generate warnings:

testUnexported = True

pattern TestExported <- True

pattern TestUnexported <- True
