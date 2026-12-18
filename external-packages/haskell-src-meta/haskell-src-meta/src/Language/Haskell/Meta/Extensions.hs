{-# LANGUAGE CPP #-}
{- |
  Module      :  Language.Haskell.Meta.Parse
  Copyright   :  (c) Serokell 2022, Adam Bergmark 2022
  License     :  BSD3
  Maintainer  :  Adam Bergmark <adam@bergmark.nl>
  Stability   :  experimental
  Portability :  portable (template-haskell)
-}

module Language.Haskell.Meta.Extensions (
  toExtension,
  fromExtension
 ) where

import Data.Maybe (Maybe(Just, Nothing))

import qualified Language.Haskell.Exts.Extension as Exts
import qualified Language.Haskell.TH.Syntax      as TH


-----------------------------------------------------------------------------

-- * To template-haskell

-- | Returns @Nothing@ when the extension is not supported by template-haskell.
toExtension :: Exts.KnownExtension -> Maybe TH.Extension
toExtension e = case e of
  Exts.OverlappingInstances       -> Nothing
  Exts.UndecidableInstances       -> Just TH.UndecidableInstances
  Exts.IncoherentInstances        -> Nothing
  Exts.InstanceSigs               -> Nothing
  Exts.DoRec                      -> Nothing
  Exts.RecursiveDo                -> Nothing
  Exts.ParallelListComp           -> Nothing
  Exts.MultiParamTypeClasses      -> Nothing
  Exts.MonomorphismRestriction    -> Nothing
  Exts.FunctionalDependencies     -> Just TH.FunctionalDependencies
  Exts.Rank2Types                 -> Nothing
  Exts.RankNTypes                 -> Nothing
  Exts.PolymorphicComponents      -> Nothing
  Exts.ExistentialQuantification  -> Nothing
  Exts.ScopedTypeVariables        -> Nothing
  Exts.PatternSignatures          -> Nothing
  Exts.ImplicitParams             -> Just TH.ImplicitParams
  Exts.FlexibleContexts           -> Nothing
  Exts.FlexibleInstances          -> Nothing
  Exts.EmptyDataDecls             -> Just TH.EmptyDataDecls
  Exts.CPP                        -> Just TH.Cpp
  Exts.KindSignatures             -> Nothing
  Exts.BangPatterns               -> Just TH.BangPatterns
  Exts.TypeSynonymInstances       -> Nothing
  Exts.TemplateHaskell            -> Just TH.TemplateHaskell
  Exts.ForeignFunctionInterface   -> Just TH.ForeignFunctionInterface
  Exts.Arrows                     -> Nothing
  Exts.Generics                   -> Nothing
  Exts.ImplicitPrelude            -> Nothing
  Exts.NamedFieldPuns             -> Nothing
  Exts.PatternGuards              -> Just TH.PatternGuards
  Exts.GeneralizedNewtypeDeriving -> Just TH.GeneralizedNewtypeDeriving
  Exts.DeriveAnyClass             -> Just TH.DeriveAnyClass
  Exts.ExtensibleRecords          -> Nothing
  Exts.RestrictedTypeSynonyms     -> Nothing
  Exts.HereDocuments              -> Nothing
  Exts.MagicHash                  -> Just TH.MagicHash
  Exts.BinaryLiterals             -> Nothing
  Exts.TypeFamilies               -> Nothing
  Exts.StandaloneDeriving         -> Just TH.StandaloneDeriving
  Exts.UnicodeSyntax              -> Just TH.UnicodeSyntax
  Exts.UnliftedFFITypes           -> Just TH.UnliftedFFITypes
  Exts.LiberalTypeSynonyms        -> Just TH.LiberalTypeSynonyms
  Exts.TypeOperators              -> Just TH.TypeOperators
  Exts.ParallelArrays             -> Nothing
  Exts.RecordWildCards            -> Just TH.RecordWildCards
  Exts.RecordPuns                 -> Just TH.NamedFieldPuns
  Exts.DisambiguateRecordFields   -> Nothing
  Exts.OverloadedStrings          -> Just TH.OverloadedStrings
  Exts.GADTs                      -> Nothing
  Exts.MonoPatBinds               ->
    Nothing
  Exts.RelaxedPolyRec             -> Nothing
  Exts.ExtendedDefaultRules       -> Just TH.ExtendedDefaultRules
  Exts.UnboxedTuples              -> Just TH.UnboxedTuples
  Exts.DeriveDataTypeable         -> Nothing
  Exts.ConstrainedClassMethods    -> Nothing
  Exts.PackageImports             -> Just TH.PackageImports
  Exts.LambdaCase                 -> Nothing
  Exts.EmptyCase                  -> Just TH.EmptyCase
  Exts.NewQualifiedOperators      -> Nothing
  Exts.PostfixOperators           -> Just TH.PostfixOperators
  Exts.QuasiQuotes                -> Just TH.QuasiQuotes
  Exts.TransformListComp          -> Just TH.TransformListComp
  Exts.ViewPatterns               -> Just TH.ViewPatterns
  Exts.XmlSyntax                  -> Nothing
  Exts.RegularPatterns            -> Nothing
  Exts.TupleSections              -> Just TH.TupleSections
  Exts.GHCForeignImportPrim       -> Just TH.GHCForeignImportPrim
  Exts.NPlusKPatterns             -> Nothing
  Exts.DoAndIfThenElse            -> Just TH.DoAndIfThenElse
  Exts.RebindableSyntax           -> Nothing
  Exts.ExplicitForAll             -> Nothing
  Exts.DatatypeContexts           -> Nothing
  Exts.MonoLocalBinds             -> Nothing
  Exts.DeriveFunctor              -> Just TH.DeriveFunctor
  Exts.DeriveGeneric              -> Just TH.DeriveGeneric
  Exts.DeriveTraversable          -> Just TH.DeriveTraversable
  Exts.DeriveFoldable             -> Just TH.DeriveFoldable
  Exts.NondecreasingIndentation   -> Nothing
  Exts.InterruptibleFFI           -> Just TH.InterruptibleFFI
  Exts.CApiFFI                    -> Just TH.CApiFFI
  Exts.JavaScriptFFI              -> Just TH.JavaScriptFFI
  Exts.ExplicitNamespaces         -> Nothing
  Exts.DataKinds                  -> Nothing
  Exts.PolyKinds                  -> Nothing
  Exts.MultiWayIf                 -> Just TH.MultiWayIf
  Exts.SafeImports                -> Nothing
  Exts.Safe                       -> Nothing
  Exts.Trustworthy                -> Nothing
  Exts.DefaultSignatures          -> Just TH.DefaultSignatures
  Exts.ConstraintKinds            -> Just TH.ConstraintKinds
  Exts.RoleAnnotations            -> Just TH.RoleAnnotations
  Exts.PatternSynonyms            -> Just TH.PatternSynonyms
  Exts.PartialTypeSignatures      -> Just TH.PartialTypeSignatures
  Exts.NamedWildCards             -> Just TH.NamedWildCards
  Exts.TypeApplications           -> Just TH.TypeApplications
  Exts.TypeFamilyDependencies     -> Just TH.TypeFamilyDependencies
  Exts.OverloadedLabels           -> Just TH.OverloadedLabels
  Exts.DerivingStrategies         -> Just TH.DerivingStrategies
  Exts.UnboxedSums                -> Just TH.UnboxedSums
  Exts.TypeInType                 -> Nothing
  Exts.Strict                     -> Just TH.Strict
  Exts.StrictData                 -> Just TH.StrictData

  Exts.DerivingVia                ->
    Just TH.DerivingVia

  Exts.QuantifiedConstraints      ->
    Just TH.QuantifiedConstraints

  Exts.BlockArguments             ->
    Just TH.BlockArguments

  Exts.ImportQualifiedPost        ->
      Just TH.ImportQualifiedPost

  Exts.ImpredicativeTypes         -> Nothing

  -- NB: when adding a case here, you may also need to update `fromExtension`


-----------------------------------------------------------------------------

-- * From template-haskell

-- | Returns @Nothing@ when the extension is not supported by haskell-src-exts.
fromExtension :: TH.Extension -> Maybe Exts.KnownExtension
fromExtension e = case e of
  TH.Cpp                               -> Just Exts.CPP
  TH.UndecidableInstances              -> Just Exts.UndecidableInstances
  TH.UndecidableSuperClasses           -> Nothing
  TH.ExtendedDefaultRules              -> Just Exts.ExtendedDefaultRules
  TH.ForeignFunctionInterface          -> Just Exts.ForeignFunctionInterface
  TH.UnliftedFFITypes                  -> Just Exts.UnliftedFFITypes
  TH.InterruptibleFFI                  -> Just Exts.InterruptibleFFI
  TH.CApiFFI                           -> Just Exts.CApiFFI
  TH.GHCForeignImportPrim              -> Just Exts.GHCForeignImportPrim
  TH.JavaScriptFFI                     -> Just Exts.JavaScriptFFI
  TH.TemplateHaskell                   -> Just Exts.TemplateHaskell
  TH.TemplateHaskellQuotes             -> Nothing
  TH.QuasiQuotes                       -> Just Exts.QuasiQuotes
  TH.ImplicitParams                    -> Just Exts.ImplicitParams
  TH.AllowAmbiguousTypes               -> Nothing
  TH.UnboxedTuples                     -> Just Exts.UnboxedTuples
  TH.UnboxedSums                       -> Just Exts.UnboxedSums
  TH.BangPatterns                      -> Just Exts.BangPatterns
  TH.TypeFamilyDependencies            -> Just Exts.TypeFamilyDependencies
  TH.OverloadedStrings                 -> Just Exts.OverloadedStrings
  TH.OverloadedLists                   -> Nothing
  TH.RecordWildCards                   -> Just Exts.RecordWildCards
  TH.NamedFieldPuns                    -> Just Exts.RecordPuns
  TH.UnliftedDatatypes -> Nothing
  TH.LinearTypes -> Nothing
  TH.LexicalNegation -> Nothing
  TH.FieldSelectors -> Nothing
  TH.OverloadedRecordDot -> Nothing
  TH.OverloadedRecordUpdate -> Nothing
  TH.ViewPatterns                      -> Just Exts.ViewPatterns
  TH.DoAndIfThenElse                   -> Just Exts.DoAndIfThenElse
  TH.ConstraintKinds                   -> Just Exts.ConstraintKinds
  TH.StandaloneDeriving                -> Just Exts.StandaloneDeriving
  TH.DeriveFunctor                     -> Just Exts.DeriveFunctor
  TH.DeriveTraversable                 -> Just Exts.DeriveTraversable
  TH.DeriveFoldable                    -> Just Exts.DeriveFoldable
  TH.DeriveGeneric                     -> Just Exts.DeriveGeneric
  TH.DefaultSignatures                 -> Just Exts.DefaultSignatures
  TH.DeriveAnyClass                    -> Just Exts.DeriveAnyClass
  TH.DeriveLift                        -> Nothing
  TH.DerivingStrategies                -> Just Exts.DerivingStrategies
  TH.FunctionalDependencies            -> Just Exts.FunctionalDependencies
  TH.UnicodeSyntax                     -> Just Exts.UnicodeSyntax
  TH.MagicHash                         -> Just Exts.MagicHash
  TH.EmptyDataDecls                    -> Just Exts.EmptyDataDecls
  TH.RoleAnnotations                   -> Just Exts.RoleAnnotations
  TH.TransformListComp                 -> Just Exts.TransformListComp
  TH.MonadComprehensions               -> Nothing
  TH.GeneralizedNewtypeDeriving        -> Just Exts.GeneralizedNewtypeDeriving
  TH.PostfixOperators                  -> Just Exts.PostfixOperators
  TH.TupleSections                     -> Just Exts.TupleSections
  TH.PatternGuards                     -> Just Exts.PatternGuards
  TH.LiberalTypeSynonyms               -> Just Exts.LiberalTypeSynonyms
  TH.TypeOperators                     -> Just Exts.TypeOperators
  TH.PackageImports                    -> Just Exts.PackageImports
  TH.RelaxedLayout                     -> Nothing
  TH.MultiWayIf                        -> Just Exts.MultiWayIf
  TH.NegativeLiterals                  -> Nothing
  TH.OverloadedLabels                  -> Just Exts.OverloadedLabels
  TH.EmptyCase                         -> Just Exts.EmptyCase
  TH.PatternSynonyms                   -> Just Exts.PatternSynonyms
  TH.PartialTypeSignatures             -> Just Exts.PartialTypeSignatures
  TH.NamedWildCards                    -> Just Exts.NamedWildCards
  TH.StaticPointers                    -> Nothing
  TH.TypeApplications                  -> Just Exts.TypeApplications
  TH.Strict                            -> Just Exts.Strict
  TH.StrictData                        -> Just Exts.StrictData

-- 2.13.0 ----------------------------------------
  TH.EmptyDataDeriving                 -> Nothing

-- 2.14.0 ----------------------------------------

  TH.DerivingVia                       ->
    Just Exts.DerivingVia

  TH.QuantifiedConstraints             ->
    Just Exts.QuantifiedConstraints

  TH.BlockArguments                    ->
    Just Exts.BlockArguments


-- 2.16.0 ----------------------------------------
  TH.UnliftedNewtypes                  -> Nothing
  TH.ImportQualifiedPost               ->
    Just Exts.ImportQualifiedPost

-- 2.20.0 ---------------------------------------

  TH.TypeData                          -> Nothing

-- 2.21.0 ---------------------------------------

  TH.TypeAbstractions                  -> Nothing
  TH.ExtendedLiterals                  -> Nothing

-- 2.22.0 ---------------------------------------

  TH.RequiredTypeArguments             -> Nothing

-- 2.23.0 ---------------------------------------

  TH.NamedDefaults                     -> Nothing
  TH.OrPatterns                        -> Nothing

-- 2.25.0 ---------------------------------------

  TH.Modifiers                         -> Nothing
  TH.LazyFieldAnnotations              -> Nothing

  -- NB: when adding a case here, you may also need to update `toExtension`


-----------------------------------------------------------------------------
