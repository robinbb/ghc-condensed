{-# LANGUAGE PatternSynonyms #-}
module DRFPatSynExport_A where
import Prelude
data S = MkS { m :: Int }
pattern MkT { m } = m
