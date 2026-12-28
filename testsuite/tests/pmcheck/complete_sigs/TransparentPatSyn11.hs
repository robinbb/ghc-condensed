-- The patterns of Data.Sequence and Data.Text have no COMPLETE pragma:
-- all of a type's patterns view through one function, or match a data
-- constructor, so the checker proves which matches are total. The first
-- group is accepted; each match of the second is an error.
module TransparentPatSyn11 where

import Prelude (Char, Int, Integer, fromInteger, (+))
import Data.Sequence (Seq, data Empty, data (:<|), data (:|>))
import qualified Data.Text as T
import qualified Data.Text.Lazy as L
import Data.Time.Calendar (Year, data BeforeCommonEra, data CommonEra)

-- Total
front, rear, both :: Seq Int -> Int
front Empty      = 0
front (x :<| xs) = x + front xs
rear (xs :|> x) = rear xs + x
rear Empty      = 0
both Empty              = 0
both (x :<| Empty)      = x
both (x :<| (xs :|> y)) = x + both xs + y

strict :: T.Text -> T.Text -> Char
strict (c T.:< _) _ = c
strict T.Empty (_ T.:> c) = c
strict T.Empty T.Empty = 'e'

lazy :: L.Text -> L.Text -> Char
lazy (c L.:< _) _ = c
lazy L.Empty (_ L.:> c) = c
lazy L.Empty L.Empty = 'e'

era :: Year -> Integer
era (CommonEra n)       = n
era (BeforeCommonEra n) = n

-- Missing: a sequence of two elements or more
missing1 :: Seq Int -> Int
missing1 Empty         = 0
missing1 (x :<| Empty) = x

-- Missing: the empty text
missing2 :: T.Text -> Char
missing2 (c T.:< _) = c

-- Missing: the years before the common era
missing3 :: Year -> Integer
missing3 (CommonEra n) = n

-- Redundant: what has a front has a rear
redundant1 :: Seq Int -> Int
redundant1 (x :<| _) = x
redundant1 (_ :|> x) = x
redundant1 Empty     = 0

redundant2 :: L.Text -> Char
redundant2 (_ L.:> c) = c
redundant2 (c L.:< _) = c
redundant2 L.Empty    = 'e'
