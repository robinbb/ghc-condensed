{-# LANGUAGE TypeOperators #-}

-- This is a performance test.  In GHC 6.4, it simply wouldn't compile
-- because the types got exponentially large, due to poor handling of
-- type synonyms

module ShouldCompile where

import Data.Bool (Bool)
import Data.Eq (Eq)
import Data.Enum (Enum)
import Data.String (String)
import Text.Read (Read)
import Text.Show (Show)

import Data.Word

data HNil      = HNil      deriving (Eq,Show,Read)
data HCons e l = HCons e l deriving (Eq,Show,Read)

type e :*: l = HCons e l
        -- In GHC 6.4 the deeply-nested use of this
        -- synonym gave rise to exponential behaviour

--- list endian16
newtype Tables = Tables [TableInfo] deriving (Show)

type TableInfo =
    AvgPot :*:
    NumPlayers :*:
    Waiting :*:
    PlayersFlop :*:
    TableName :*:
    TableID :*:
    GameType :*:
    InfoMaxPlayers :*:
    RealMoneyTable :*:
    LowBet :*:
    HighBet :*:
    MinStartMoney :*:
    MaxStartMoney :*:
    GamesPerHour :*:
    TourType :*:
    TourID :*:
    BetType :*:
    CantReturnLess :*:
    AffiliateID :*:
    NIsResurrecting :*:
    MinutesForTimeout :*:
    SeatsToResurrect :*:
    LangID :*:
    HNil

newtype TourType = TourType TourType_ deriving (Show)
newtype AvgPot = AvgPot Word64 deriving (Show)
newtype NumPlayers = NumPlayers Word16 deriving (Show)
newtype Waiting = Waiting Word16 deriving (Show)
newtype PlayersFlop = PlayersFlop Word8 deriving (Show)
newtype TableName = TableName String deriving (Show)
newtype TableID = TableID Word32 deriving (Show)
newtype OldTableID = OldTableID Word32 deriving (Show)
newtype GameType = GameType GameType_ deriving (Show)
newtype InfoMaxPlayers = InfoMaxPlayers Word16 deriving (Show)
newtype RealMoneyTable = RealMoneyTable Bool deriving (Show)
newtype LowBet = LowBet RealMoney_ deriving (Show)
newtype HighBet = HighBet RealMoney_ deriving (Show)
newtype MinStartMoney = MinStartMoney RealMoney_ deriving (Show)
newtype MaxStartMoney = MaxStartMoney RealMoney_ deriving (Show)
newtype GamesPerHour = GamesPerHour Word16 deriving (Show)
newtype TourID = TourID Word32 deriving (Show)
newtype BetType = BetType BetType_ deriving (Show)
newtype CantReturnLess = CantReturnLess Word32 deriving (Show)
newtype AffiliateID = AffiliateID [Word8] deriving (Show)
newtype NIsResurrecting = NIsResurrecting Word32 deriving (Show)
newtype MinutesForTimeout = MinutesForTimeout Word32 deriving (Show)
newtype SeatsToResurrect = SeatsToResurrect Word32 deriving (Show)
newtype LangID = LangID Word32 deriving (Show)

data GameType_
    = EmptyGame
    | Holdem
    | OmahaHoldem
    | OmahaHiLo
    | SevenCardStud
    | SevenCardStudLoHi
    | OneToOne
    | OneToOneOmaha
    | OneToOne7CS
    | OneToOneOmahaHL
    | OneToOne7CSHL
    | TeenPatti
    | OneToOneTeenPatti
      deriving (Eq, Show)

type RealMoney_ = Word64

data TourType_
    = TourNone
    | TourSingle
    | TourMulti
    | TourHeadsUpMulti
    deriving (Enum, Eq, Show)

data BetType_
    = BetNone
    | BetFixed
    | BetPotLimit
    | BetNoLimit
    | BetBigRiver
    | BetTeenPatti
    | BetTeenPattiFixed
    deriving (Enum, Eq, Show)

