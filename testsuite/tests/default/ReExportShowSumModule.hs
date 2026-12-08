{-# LANGUAGE Haskell2010, NamedDefaults #-}

module ReExportShowSumModule (module ExportShowSum) where

-- Dummy alone: an import list names no default, and the re-export must
-- export something
import ExportShowSum (Dummy(..))
