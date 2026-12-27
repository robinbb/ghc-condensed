-- | A test for ensuring that GHC's supporting language extensions remains in
-- sync with Cabal's own extension list.
--
-- If you have ended up here due to a test failure, please see
-- Note [Adding a language extension] in compiler/GHC/Driver/Session.hs.

module Main (main) where

import Prelude (fromInteger)

import Data.List (map, null, (++))
import Data.Function (($))
import Data.Enum (Enum(toEnum))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Control.Monad
import Data.List ( (\\) )
import GHC.Driver.Session
import Language.Haskell.Extension

main :: IO ()
main = do
    let ghcExtensions = map flagSpecName xFlags
        cabalExtensions = map show [ toEnum 0 :: KnownExtension .. ]
        ghcOnlyExtensions = ghcExtensions \\ cabalExtensions
        cabalOnlyExtensions = cabalExtensions \\ ghcExtensions
    check "GHC-only flags" expectedGhcOnlyExtensions ghcOnlyExtensions
    check "Cabal-only flags" expectedCabalOnlyExtensions cabalOnlyExtensions

check :: String -> [String] -> [String] -> IO ()
check title expected got
    = do let unexpected = got \\ expected
             missing = expected \\ got
             showProblems problemType problems
                 = unless (null problems) $
                       do putStrLn (title ++ ": " ++ problemType)
                          putStrLn "-----"
                          mapM_ putStrLn problems
                          putStrLn "-----"
                          putStrLn ""
         showProblems "Unexpected flags" unexpected
         showProblems "Missing flags" missing

-- See Note [Adding a language extension] in compiler/GHC/Driver/Session.hs.
expectedGhcOnlyExtensions :: [String]
expectedGhcOnlyExtensions = [ "LazyFieldAnnotations" ]

expectedCabalOnlyExtensions :: [String]
expectedCabalOnlyExtensions = ["Generics",
                               "RebindableSyntax",
                               "ExtensibleRecords",
                               "RestrictedTypeSynonyms",
                               "HereDocuments",
                               "NewQualifiedOperators",
                               "XmlSyntax",
                               "RegularPatterns",
                               "SafeImports",
                               "Safe",
                               "Unsafe",
                               "Trustworthy",
                               "MonadFailDesugaring",
                               "MonoPatBinds",
                               "ConstrainedClassMethods",
                               "MultiParamTypeClasses",
                               "NullaryTypeClasses",
                               "Rank2Types",
                               "PolymorphicComponents",
                               "AlternativeLayoutRule",
                               "AlternativeLayoutRuleTransitional",
                               "DoRec",
                               "RecordPuns",
                               "NamedFieldPuns",
                               "ImplicitParams",
                               "LexicalNegation",
                               "NegativeLiterals",
                               "PatternSignatures",
                               "AutoDeriveTypeable",
                               "DatatypeContexts",
                               "OverlappingInstances",
                               "IncoherentInstances",
                               "TypeInType",
                               "ExplicitForAll",
                               "DataKinds",
                               "KindSignatures",
                               "InstanceSigs",
                               "PolyKinds",
                               "RelaxedPolyRec",
                               "ParallelArrays",
                               "CUSKs",
                               "StarIsType",
                               "DeepSubsumption",
                               "DeriveDataTypeable",
                               "RankNTypes",
                               "ParallelListComp",
                               "RecursiveDo",
                               "ScopedTypeVariables",
                               "NPlusKPatterns",
                               "NondecreasingIndentation",
                               "DisambiguateRecordFields",
                               "DuplicateRecordFields",
                               "Arrows",
                               "LambdaCase",
                               "TraditionalRecordSyntax",
                               "MonomorphismRestriction",
                               "ApplicativeDo",
                               "QualifiedDo",
                               "ExplicitNamespaces",
                               "StandaloneKindSignatures",
                               "BinaryLiterals",
                               "HexFloatLiterals",
                               "NumDecimals",
                               "NumericUnderscores",
                               "MultilineStrings",
                               "FlexibleContexts",
                               "FlexibleInstances",
                               "TypeSynonymInstances",
                               "ListTuplePuns",
                               "ImplicitPrelude",
                               "ImpredicativeTypes",
                               "MonoLocalBinds",
                               "TypeFamilies",
                               "GADTs",
                               "GADTSyntax",
                               "ExistentialQuantification",
                               "ExplicitLevelImports",
                               "ImplicitStagePersistence",
                               "QualifiedStrings"
                              ]
