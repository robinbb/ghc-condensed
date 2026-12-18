module Main where

import Prelude (fromInteger)

import Data.List (elem, map, span, (++))
import Data.Bool (Bool(False, True), otherwise)
import Data.Function (($))
import Data.Eq (Eq((/=), (==)))
import Data.Int (Int)
import Data.String (String)
import Text.Read (read)
import System.IO (getContents, print)
import Prelude (error)

import GRIP
import PSlib
import Graph
import Parse
import Pool
import Activity
import Spark
--import Prog (prog)

import Control.Monad
import System.Environment
import NofibUtils

main = do
  (n:str) <- getArgs
  input <- getContents
  replicateM_ (read n) $ do
                i <- salt input
                print (hash (control i (map parseLine (condenseArgs str))))

control input args = form (graph input)
  where
    form :: (String -> Postscript)
    form = if (sizeX==0) then (if (elem G args) then gspostscript else postscript)
            else ePostscript (sizeX,sizeY)
    graph :: String -> Postscript
    graph stats = if (elem P args) then poolGraph processors stats
            else if orderSp/=[] then sparkGraph orderSp processors stats
                    else activityGraph orderAct processors stats

    orderAct = case lookUp (A defaultAct) args of { A orderAct' -> orderAct'; _ -> error "control: unexpected value" }
    orderSp = case lookUp (S []) args of { S orderSp' -> orderSp'; _ -> error "control: unexpected value" }
    (sizeX, sizeY) = case lookUp (E 0 0) args of { E sizeX' sizeY' -> (sizeX', sizeY'); _ -> error "control: unexpected value" }
    processors = case lookUp (PS []) args of { PS processors' -> processors'; _ -> error "control: unexpected value" }

condenseArgs :: [String] -> [String]
condenseArgs [] = []
condenseArgs (arg@('-':_):more) = arg:condenseArgs more
condenseArgs [a,b] = [a++" "++b]
condenseArgs a = a


lookUp :: Args -> [Args] -> Args
lookUp a [] = a
lookUp a (b:bs) | a==b = b
                | otherwise = lookUp a bs

data Args = A [Activity]
          | S [Spark]
          | P
          | E Int Int
          | F
          | G
          | PS [PElement]
          | IO (String,String)

instance Eq Args where
        (==) (A _) (A _) = True
        (==) (S _) (S _) = True
        (==) P P = True
        (==) (E _ _) (E _ _) = True
        (==) F F = True
        (==) G G = True
        (==) (PS _) (PS _) = True
        (==) (IO _) (IO _) = True
        (==) _ _ = False

defaultAct = [GC,REDN,IDLE,FLUSH]
defaultSp = [RESUMED,USED,CREATED,LOST]
defaultSize = (15::Int,10::Int)
defaultPS = [PE "14" 1]

instance Parse Args where
        parseType ('-':'A':string) = (A order,more)
                where
                order = if (whiteSpace string)=="" then defaultAct
                                 else x
                (x,more) = parse string
        parseType ('-':'S':string) = (S order,more)
                where
                order = if (whiteSpace string=="") then defaultSp
                                 else x
                (x,more) = parse string
        parseType ('-':'P':string) = (P,string)
        parseType ('-':'E':string) = (E x y,"")
                where
                (x,y) = if (whiteSpace string) == "" then defaultSize
                                else (p,q)
                (p, a) = case parse string of { (p'','x':a') -> (p'', a'); _ -> error "parseType: unexpected value" }
                (q,_) = parse a
        parseType ('-':'F':string) = (F,string)
        parseType ('-':'G':string) = (G,string)
        parseType ('-':'p':string) = (PS processors,more)
                where
                (processors,more) = parse string
        parseType ('-':string) = error("Illegal flag to GRIP-graph : -" ++ string ++ "\n")
        parseType string = (IO files,"")
                where
                files = if string == "" then ("stdin","stdout")
                                else if (whiteSpace more) == "" then (file1,file1++".ps")
                                        else (file1,file2)
                (file1,more) = span (\x->x/=' ') string
                (file2,_) = span (\x->x/=' ') (whiteSpace (more++" "))
