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
  Exts.ExistentialQuantification  -> Just TH.ExistentialQuantification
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
  Exts.TypeFamilies               -> Just TH.TypeFamilies
  Exts.StandaloneDeriving         -> Just TH.StandaloneDeriving
  Exts.UnicodeSyntax              -> Just TH.UnicodeSyntax
  Exts.UnliftedFFITypes           -> Just TH.UnliftedFFITypes
  Exts.LiberalTypeSynonyms        -> Just TH.LiberalTypeSynonyms
  Exts.TypeOperators              -> Just TH.TypeOperators
  Exts.ParallelArrays             -> Nothing
  Exts.RecordWildCards            -> Just TH.RecordWildCards
#if __GLASGOW_HASKELL__ >= 904
  Exts.RecordPuns                 -> Just TH.NamedFieldPuns
#else
  Exts.RecordPuns                 -> Just TH.RecordPuns
#endif
  Exts.DisambiguateRecordFields   -> Nothing
  Exts.OverloadedStrings          -> Just TH.OverloadedStrings
  Exts.GADTs                      -> Just TH.GADTs
  Exts.MonoPatBinds               ->
#if !MIN_VERSION_template_haskell(2,18,0)
    Just TH.MonoPatBinds
#else
    Nothing
#endif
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
  Exts.MonoLocalBinds             -> Just TH.MonoLocalBinds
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
#if MIN_VERSION_haskell_src_exts(1,21,0)
  Exts.TypeInType                 -> Nothing
#endif
  Exts.Strict                     -> Just TH.Strict
  Exts.StrictData                 -> Just TH.StrictData

#if MIN_VERSION_haskell_src_exts(1,21,0)
  Exts.DerivingVia                ->
#if MIN_VERSION_template_haskell(2,14,0)
    Just TH.DerivingVia
#else
    Nothing
#endif
#endif

#if MIN_VERSION_haskell_src_exts(1,22,0)
  Exts.QuantifiedConstraints      ->
#if MIN_VERSION_template_haskell(2,14,0)
    Just TH.QuantifiedConstraints
#else
    Nothing
#endif
#endif

#if MIN_VERSION_haskell_src_exts(1,23,0)
  Exts.BlockArguments             ->
#if MIN_VERSION_template_haskell(2,14,0)
    Just TH.BlockArguments
#else
    Nothing
#endif
#endif

#if MIN_VERSION_haskell_src_exts(1,24,0)
  Exts.ImportQualifiedPost        ->
#if MIN_VERSION_template_haskell(2,16,0)
      Just TH.ImportQualifiedPost
#else
      Nothing
#endif
#endif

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
#if !MIN_VERSION_template_haskell(2,18,0)
  TH.MonoPatBinds                      -> Just Exts.MonoPatBinds
#endif
  TH.MonoLocalBinds                    -> Just Exts.MonoLocalBinds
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
  TH.TypeFamilies                      -> Just Exts.TypeFamilies
  TH.TypeFamilyDependencies            -> Just Exts.TypeFamilyDependencies
  TH.OverloadedStrings                 -> Just Exts.OverloadedStrings
  TH.OverloadedLists                   -> Nothing
  TH.RecordWildCards                   -> Just Exts.RecordWildCards
#if __GLASGOW_HASKELL__ >= 904
  TH.NamedFieldPuns                    -> Just Exts.RecordPuns
  TH.UnliftedDatatypes -> Nothing
  TH.LinearTypes -> Nothing
  TH.LexicalNegation -> Nothing
  TH.FieldSelectors -> Nothing
  TH.OverloadedRecordDot -> Nothing
  TH.OverloadedRecordUpdate -> Nothing
#else
  TH.RecordPuns                        -> Just Exts.RecordPuns
#endif
  TH.ViewPatterns                      -> Just Exts.ViewPatterns
  TH.GADTs                             -> Just Exts.GADTs
  TH.GADTSyntax                        -> Nothing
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
  TH.ExistentialQuantification         -> Just Exts.ExistentialQuantification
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
#if !MIN_VERSION_template_haskell(2,18,0)
  TH.MonadFailDesugaring               -> Nothing
#endif

-- 2.13.0 ----------------------------------------
#if MIN_VERSION_template_haskell(2,13,0)
  TH.EmptyDataDeriving                 -> Nothing
#endif

-- 2.14.0 ----------------------------------------
#if MIN_VERSION_template_haskell(2,14,0)

  TH.DerivingVia                       ->
#if MIN_VERSION_haskell_src_exts(1,21,0)
    Just Exts.DerivingVia
#else
    Nothing
#endif

  TH.QuantifiedConstraints             ->
#if MIN_VERSION_haskell_src_exts(1,22,0)
    Just Exts.QuantifiedConstraints
#else
    Nothing
#endif

  TH.BlockArguments                    ->
#if MIN_VERSION_haskell_src_exts(1,23,0)
    Just Exts.BlockArguments
#else
    Nothing
#endif

#endif

-- 2.16.0 ----------------------------------------
#if MIN_VERSION_template_haskell(2,16,0)
  TH.UnliftedNewtypes                  -> Nothing
  TH.ImportQualifiedPost               ->
#if MIN_VERSION_haskell_src_exts(1,24,0)
    Just Exts.ImportQualifiedPost
#else
    Nothing
#endif
#endif

-- 2.20.0 ---------------------------------------

#if MIN_VERSION_template_haskell(2,20,0)
  TH.TypeData                          -> Nothing
#endif

-- 2.21.0 ---------------------------------------

#if MIN_VERSION_template_haskell(2,21,0)
  TH.TypeAbstractions                  -> Nothing
  TH.ExtendedLiterals                  -> Nothing
#endif

-- 2.22.0 ---------------------------------------

#if MIN_VERSION_template_haskell(2,22,0)
  TH.RequiredTypeArguments             -> Nothing
#endif

-- 2.23.0 ---------------------------------------

#if MIN_VERSION_template_haskell(2,23,0)
  TH.NamedDefaults                     -> Nothing
  TH.OrPatterns                        -> Nothing
#endif

-- 2.25.0 ---------------------------------------

#if MIN_VERSION_template_haskell(2,25,0)
  TH.Modifiers                         -> Nothing
  TH.LazyFieldAnnotations              -> Nothing
#endif

  -- NB: when adding a case here, you may also need to update `toExtension`


-----------------------------------------------------------------------------
