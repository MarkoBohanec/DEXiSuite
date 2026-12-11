// DexiDomlem.pas is part of
//
// DEXiLibrary, DEXi Decision Modeling Software Library
//
// Copyright (C) 2026 Marko Bohanec
//
// DEXiLibrary is free software, distributed under terms of the GNU General Public License
// as published by the Free Software Foundation, either version 3 of the License,
// or (at your option) any later version.
//
// ----------
// DexiDomlem.pas implements DOMLEM rule learning algorithm.
// J. Blaszczynski, R. Slowinski, M. Szelag:
//      Probabilistic rough set approaches to ordinal classification with monotonicity constraints
//      in: E. Hüllermeier, R.  Kruse, F. Hoffmann (Eds.), IPMU 2010,
//      Lecture Notes in Artificial Intelligence, vol. 6178, Springer, Berlin Heidelberg, 2010, pp. 99–108.
// J. Blaszczynski, R. Slowinski, M. Szelag:
//      Sequential covering rule induction algorithm for variable consistency rough set approaches
//      Inform. Sci. 181  (2011) 987–1002.
// Adapted from source code provided by Kimi K3 2026-10-09.
// ----------

namespace DexiLibrary;

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

interface

 uses
  DexiUtils,
  RemObjects.Elements.RTL;

type
  DomlemDirection = public enum (Up, Down);
  DomlemCompOp    = public enum (Le, Ge);
  DomlemOpFormat  = public enum (Pref, Compact, Split);
  DomlemRuleKind  = public enum (Certain, Possible);

type
  /// <summary>
  /// An elementary ordinal condition: "criterion >= value" or "criterion <= value".
  /// '>=' and '<=' are preferential operators: "better or equal", "worse of equal".
  /// </summary>
  DomlemCondition = public class (IEquatable<DomlemCondition>)
  private
    fArgument: Integer;
    fOp:       DomlemCompOp;
    fValue:    Integer;
  public
    constructor (aArgument: Integer; aOp: DomlemCompOp; aValue: Integer);
    class method ContainsCondition(aConditions: sequence of DomlemCondition; aCond: DomlemCondition): Boolean;
    method Covers(aTable: DomlemDecisionTable; aRule: Integer): Boolean;
    method CoversSet(aTable: DomlemDecisionTable; aRules: IntArray): IntArray;
    method &Equals(other: DomlemCondition): Boolean;
    method ToString: String; override;
    property Argument: Integer read fArgument;
    property Op: DomlemCompOp read fOp;
    property Value: Integer read fValue;
  end;

type
  /// <summary>
  /// A DOMLEM decision rule: if cond1 and cond2 and ... condn then class ['<=' or '>='] outcome [possible]
  /// </summary>
  DomlemRule = public class
  private
    fConditions: List<DomlemCondition>;
    fOutcome: Integer;
    fDirection: DomlemDirection;
    fKind: DomlemRuleKind;
  public
    constructor (aConditions: sequence of DomlemCondition; aOutcome: Integer;
                aDirection: DomlemDirection; aKind: DomlemRuleKind := DomlemRuleKind.Certain);
    method Covers(aTable: DomlemDecisionTable; aRule: Integer): Boolean;
    method CoversSet(aTable: DomlemDecisionTable; aRules: IntArray): IntArray;
    method ToString(aTable: DomlemDecisionTable): String;
    property Conditions: ImmutableList<DomlemCondition> read fConditions;
    property Count: Integer read fConditions.Count;
    property Outcome: Integer read fOutcome;
    property Direction: DomlemDirection read fDirection;
    property Kind: DomlemRuleKind read fKind;
  end;

type
  /// <summary>
  /// A wrapper over DexiTabularFunction for the purpose of DOMLEM rule-learning algorithm.
  /// </summary>
  DomlemDecisionTable = public class
  private
    fTable: DexiTabularFunction;
    fOpFormat: DomlemOpFormat := DomlemOpFormat.Compact;
    fEnteredOnly: Boolean;
  public
    // aArgs refer to input attributes
    // aRule(s) are indices of rules in fTable
    constructor (aTable: not nullable DexiTabularFunction);
    method Eligible(aRule: Integer): Boolean;
    method EligibleRules: IntArray;
    method Ge(aArgument: Integer; v1, v2: Integer): Boolean;
    method Dominates(aRule1, aRule2: Integer; aArgs: IntArray): Boolean;
    method DPlus(aRule: Integer; aArgs: IntArray): IntArray;
    method DMinus(aRule: Integer; aArgs: IntArray): IntArray;
    method ClGeq(aClass: Integer): IntArray;
    method ClLeq(aClass: Integer): IntArray;
    method LowerApproxGeq(aRules: IntArray; aArgs: IntArray): IntArray;
    method UpperApproxGeq(aRules: IntArray; aArgs: IntArray): IntArray;
    method LowerApproxLeq(aRules: IntArray; aArgs: IntArray): IntArray;
    method UpperApproxLeq(aRules: IntArray; aArgs: IntArray): IntArray;
    method PositiveRegion(aArgs: IntArray): IntArray;
    method OpString(aOp: DomlemCompOp; aFormat: DomlemOpFormat): String;
    method OpString(aOp: DomlemCompOp): String;
    method OpString(aDir: DomlemDirection; aFormat: DomlemOpFormat): String;
    method OpString(aDir: DomlemDirection): String;
    method RuleStrings(aRules: sequence of DomlemRule): List<String>;
    method RuleText(aRules: sequence of DomlemRule): String;
    property Table: DexiTabularFunction read fTable;
    property EnteredOnly: Boolean read fEnteredOnly write fEnteredOnly;
    property OpFormat: DomlemOpFormat read fOpFormat write fOpFormat;
  end;

type
  /// <summary>
  /// DOMLEM rule-learning algorithm.
  /// </summary>
  DomlemAlgorithm = public static class
  private
    method CandidateConditions(aTable: DomlemDecisionTable; aRule: Integer; aArgs: IntArray; aDir: DomlemDirection): List<DomlemCondition>;
    method BuildConditions(aTable: DomlemDecisionTable;
      aRule: Integer; aArgs: IntArray; aTarget: IntArray; aDir: DomlemDirection): List<DomlemCondition>;
  public
    /// <summary>
    /// Induces a minimal set of minimal decision rules (certain + possible).
    /// </summary>
    method InduceRules(aTable: DomlemDecisionTable; aArgs: IntArray): List<DomlemRule>;

    /// <summary>
    /// Applies all rules to obj; returns fired rules and sets lo/hi class indices.
    /// </summary>
    method Classify(aTable: DomlemDecisionTable; aRules: List<DomlemRule>; aRule: Integer; out lo: Integer; out hi: Integer): List<DomlemRule>;
  end;

implementation

{$REGION DomlemCondition}

constructor DomlemCondition(aArgument: Integer; aOp: DomlemCompOp; aValue: Integer);
begin
  inherited constructor;
  fArgument := aArgument;
  fOp       := aOp;
  fValue    := aValue;
end;

// needed for java
class method DomlemCondition.ContainsCondition(aConditions: sequence of DomlemCondition; aCond: DomlemCondition): Boolean;
begin
  result := false;
  for each lCond in aConditions do
    if aCond.Equals(lCond) then
      exit true;
end;

method DomlemCondition.Equals(other: DomlemCondition): Boolean;
begin
  result := (other <> nil) and (fArgument = other.fArgument) and (fOp = other.fOp) and (fValue = other.fValue);
end;

method DomlemCondition.ToString: String;
begin
  result := $'{fArgument} {if fOp = DomlemCompOp.Ge then ">=" else "<="} {fValue}';
end;

method DomlemCondition.Covers(aTable: DomlemDecisionTable; aRule: Integer): Boolean;
begin
  var v := aTable.Table.ArgVal[fArgument, aRule];
  result :=
    if fOp = DomlemCompOp.Ge then
      aTable.Ge(fArgument, v, fValue)
    else
      aTable.Ge(fArgument, fValue, v);
end;

method DomlemCondition.CoversSet(aTable: DomlemDecisionTable; aRules: IntArray): IntArray;
begin
  var lCovered := new List<Integer>;
  for each lRule in aRules do
    if not lCovered.Contains(lRule) then
      if Covers(aTable, lRule) then
        lCovered.Add(lRule);
  result := Utils.ListToArray(lCovered);
end;

{$ENDREGION}

{$REGION DomlemRule}

constructor DomlemRule
  (aConditions: sequence of DomlemCondition; aOutcome: Integer;
   aDirection: DomlemDirection; aKind: DomlemRuleKind := DomlemRuleKind.Certain);
begin
  inherited constructor;
  fConditions := new List<DomlemCondition>(aConditions);
  fConditions.Sort((c1, c2) -> Utils.Compare(c1.Argument, c2.Argument));
  fOutcome := aOutcome;
  fDirection := aDirection;
  fKind := aKind;
end;

method DomlemRule.Covers(aTable: DomlemDecisionTable; aRule: Integer): Boolean;
begin
  result := true;
  for each lCondition in fConditions do
    if not lCondition.Covers(aTable, aRule) then
      exit false;
end;

method DomlemRule.CoversSet(aTable: DomlemDecisionTable; aRules: IntArray): IntArray;
begin
  var lCovered := new List<Integer>;
  for each lRule in aRules do
    if Covers(aTable, lRule) then
      lCovered.Add(lRule);
  result := Utils.ListToArray(lCovered);
end;

// aTable argument is required to resolve attribute names and scale values
method DomlemRule.ToString(aTable: DomlemDecisionTable): String;
begin
  var sb := new StringBuilder;
  sb.Append("if ");
  if Count = 0 then
    sb.Append("TRUE")
  else
    for each lCondition in fConditions index x do
      begin
        var lAtt := aTable.Table.ArgAttribute[lCondition.Argument];
        if x > 0 then
          sb.Append(' and ');
        sb.Append(lAtt.Name);
        sb.Append(' ');
        sb.Append(aTable.OpString(lCondition.Op));
        sb.Append(' ');
        sb.Append(DexiDiscreteScale(lAtt.Scale).Names[lCondition.Value]);
      end;
  sb.Append(' then ');
  var lAtt := aTable.Table.Attribute;
  sb.Append(lAtt.Name);
  sb.Append(' ');
  sb.Append(aTable.OpString(fDirection));
  sb.Append(' ');
  sb.Append(DexiDiscreteScale(lAtt.Scale).Names[Outcome]);
  case Kind of
    DomlemRuleKind.Certain: {nothing} ;
    DomlemRuleKind.Possible: sb.Append(' [possible]');
  end;
  result := sb.ToString;
end;

{$ENDREGION}

{$REGION DomlemDecisionTable}

constructor DomlemDecisionTable(aTable: not nullable DexiTabularFunction);
begin
  inherited constructor;
  fTable := aTable;
  fEnteredOnly := false;
end;

method DomlemDecisionTable.Eligible(aRule: Integer): Boolean;
begin
  result := fTable.RuleEntered[aRule] or not fEnteredOnly;
end;

method DomlemDecisionTable.EligibleRules: IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      lList.Add(r);
  result := Utils.ListToArray(lList);
end;

method DomlemDecisionTable.Ge(aArgument: Integer; v1, v2: Integer): Boolean;
begin
  var lComp := fTable.CompareArgument(aArgument, v1, v2);
  result := (lComp = PrefCompare.Greater) or (lComp = PrefCompare.Equal);
end;

/// aRule1 P-dominates aRule2: at least as good on every argument in aArgs.
method DomlemDecisionTable.Dominates(aRule1, aRule2: Integer; aArgs: IntArray): Boolean;
begin
  result := true;
  for each lArg in aArgs do
    if not Ge(lArg, fTable.ArgVal[lArg, aRule1], fTable.ArgVal[lArg, aRule2]) then
      exit false;
end;

/// P-dominating set of aRule: rules that dominate aRule.
method DomlemDecisionTable.DPlus(aRule: Integer; aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Dominates(r, aRule, aArgs) then
      lList.Add(r);
  result := Utils.ListToArray(lList);
end;

/// P-dominated set of aRule: rules dominated by aRule.
method DomlemDecisionTable.DMinus(aRule: Integer; aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      if Dominates(aRule, r, aArgs) then
        lList.Add(r);
  result := Utils.ListToArray(lList);
end;

/// Upward union: rules in class aClass or better.
method DomlemDecisionTable.ClGeq(aClass: Integer): IntArray;
begin
  var lValue := new DexiIntSingle(aClass);
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      with lCompare := fTable.CompareValues(fTable.RuleValue[r], lValue) do
        if (lCompare = PrefCompare.Greater) or (lCompare = PrefCompare.Equal) then
          lList.Add(r);
  result := Utils.ListToArray(lList);
end;

/// Downward union: rules in class aClass or worse.
method DomlemDecisionTable.ClLeq(aClass: Integer): IntArray;
begin
  var lValue := new DexiIntSingle(aClass);
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      with lCompare := fTable.CompareValues(fTable.RuleValue[r], lValue) do
        if (lCompare = PrefCompare.Lower) or (lCompare = PrefCompare.Equal) then
          lList.Add(r);
  result := Utils.ListToArray(lList);
end;

/// P-lower approximation of an upward union.
method DomlemDecisionTable.LowerApproxGeq(aRules: IntArray; aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      begin
        var lPlus := DPlus(r, aArgs);
        if Utils.IsSubset(lPlus, aRules) then
          lList.Add(r);
      end;
  result := Utils.ListToArray(lList);
end;

/// P-upper approximation of an upward union.
method DomlemDecisionTable.UpperApproxGeq(aRules: IntArray; aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      begin
        var lPlus := DPlus(r, aArgs);
        if Utils.DoOverlap(lPlus, aRules) then
          lList.Add(r);
      end;
  result := Utils.ListToArray(lList);
end;

/// P-lower approximation of a downward union.
method DomlemDecisionTable.LowerApproxLeq(aRules: IntArray; aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      begin
        var lPlus := DMinus(r, aArgs);
        if Utils.IsSubset(lPlus, aRules) then
          lList.Add(r);
      end;
  result := Utils.ListToArray(lList);
end;

/// P-upper approximation of a downward union.
method DomlemDecisionTable.UpperApproxLeq(aRules: IntArray; aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for r := 0 to fTable.Count - 1 do
    if Eligible(r) then
      begin
        var lPlus := DMinus(r, aArgs);
        if Utils.DoOverlap(lPlus, aRules) then
          lList.Add(r);
      end;
  result := Utils.ListToArray(lList);
end;

/// Union of all lower approximations of the class unions.
method DomlemDecisionTable.PositiveRegion(aArgs: IntArray): IntArray;
begin
  var lList := new List<Integer>;
  for c := 1 to fTable.OutValCount - 1 do
    begin
      var lLowGeq := LowerApproxGeq(ClGeq(c), aArgs);
      for each r in lLowGeq do
        if not lList.Contains(r) then
          lList.Add(r);
    end;
  for c := 0 to fTable.OutValCount - 2 do
    begin
      var lLowLeq := LowerApproxLeq(ClGeq(c), aArgs);
      for each r in lLowLeq do
        if not lList.Contains(r) then
          lList.Add(r);
    end;
  lList.Sort((a, b) -> (Utils.Compare(a,b)));
  result := Utils.ListToArray(lList);
end;

method DomlemDecisionTable.OpString(aOp: DomlemCompOp; aFormat: DomlemOpFormat): String;
begin
  result :=
    case aFormat of
      DomlemOpFormat.Compact:
        if aOp = DomlemCompOp.Ge then #$2265
        else #$2264;
      DomlemOpFormat.Pref:
        if aOp = DomlemCompOp.Ge then #$227D
        else #$227C;
      else
        if aOp = DomlemCompOp.Ge then ">="
        else "<=";
    end;
end;

method DomlemDecisionTable.OpString(aOp: DomlemCompOp): String;
begin
  result := OpString(aOp, fOpFormat);
end;

method DomlemDecisionTable.OpString(aDir: DomlemDirection; aFormat: DomlemOpFormat): String;
begin
  var lOp := if aDir = DomlemDirection.Up then DomlemCompOp.Ge else DomlemCompOp.Le;
  result := OpString(lOp, aFormat);
end;

method DomlemDecisionTable.OpString(aDir: DomlemDirection): String;
begin
  result := OpString(aDir, fOpFormat);
end;

method DomlemDecisionTable.RuleStrings(aRules: sequence of DomlemRule): List<String>;
begin
  result := new List<String>;
  for each r in aRules do
    result.Add(r.ToString(self));
end;

method DomlemDecisionTable.RuleText(aRules: sequence of DomlemRule): String;
begin
  var sb := new StringBuilder;
  for each r in aRules do
    sb.AppendLine(r.ToString(self));
  result := sb.ToString;
end;

{$ENDREGION}

{$REGION DomlemAlgorithm}

method DomlemAlgorithm.CandidateConditions(aTable: DomlemDecisionTable; aRule: Integer; aArgs: IntArray; aDir: DomlemDirection): List<DomlemCondition>;
begin
  var lOp := if aDir = DomlemDirection.Up then DomlemCompOp.Ge else DomlemCompOp.Le;
  result := new List<DomlemCondition>;
  for each lArg in aArgs do
    begin
      var lCond := new DomlemCondition(lArg, lOp, aTable.Table.ArgVal[lArg, aRule]);
      result.Add(lCond);
    end;
end;

method DomlemAlgorithm.BuildConditions(aTable: DomlemDecisionTable;
  aRule: Integer; aArgs: IntArray; aTarget: IntArray; aDir: DomlemDirection): List<DomlemCondition>;
begin
  var lEligibleRules := aTable.EligibleRules;
  // currently covered rules
  var G := Utils.CopyIntArray(lEligibleRules);
  // covered but not in target
  var NEG := new List<Integer>(lEligibleRules);
  for each lRule in aTarget do
    NEG.Exclude(lRule);
  var E := new List<DomlemCondition>;

  // greedy: repeatedly add the best-scoring condition
  while NEG.Count > 0 do
    begin
      var best: DomlemCondition := nil;
      var bestScore := -1.0;
      var bestNeg := 0;
      var bestPos := -1;
      var best_G: IntArray := nil;
      var best_NEG: List<Integer> := nil;

      var candidates := CandidateConditions(aTable, aRule, aArgs, aDir);
      for each cond in candidates do
        begin
          if DomlemCondition.ContainsCondition(E, cond) then
            continue;
          var Gp  := cond.CoversSet(aTable, G);

          // GpNeg := Gp.Except(aTarget)
          var GpNeg := new List<Integer>;
          for each lRule in Gp do
            if not Utils.IntArrayContains(aTarget, lRule) then
              GpNeg.Include(lRule);

          // GpPos := Gp.Intersect(aTarget)
          var GpPos := new List<Integer>;
          for each lRule in Gp do
            if Utils.IntArrayContains(aTarget, lRule) then
              GpPos.Include(lRule);
          
          var score := Float(GpPos.Count) / (GpNeg.Count + 1);

          // maximize score; tie-break: fewer negatives, then more positives
          if (best = nil) or (score > bestScore) or
             ((score = bestScore) and ((GpNeg.Count < bestNeg) or 
                ((GpNeg.Count = bestNeg) and (GpPos.Count > bestPos)))) then
            begin
              best := cond;
              bestScore := score;
              bestNeg := GpNeg.Count;
              bestPos := GpPos.Count;
              best_G := Gp;
              best_NEG := GpNeg;
            end;
        end;

    E.Add(best);
    G := best_G;
    NEG := best_NEG;
  end;

  // minimality check (rough-set sense): drop any redundant condition
  var changed := true;
  while changed do
    begin
      changed := false;
      for each cond in E.ToArray do
        begin
          var rest := new List<DomlemCondition>;
          for each c in E do
            if not c.Equals(cond) then
              rest.Add(c);
          var covered := Utils.CopyIntArray(lEligibleRules);
          for each c in rest do
            covered := c.CoversSet(aTable, covered);
          if Utils.IsSubset(covered, aTarget) then
            begin
              E.Remove(cond);
              changed := true;
              break;
            end;
        end;
    end;
  result := E;
end;

method DomlemAlgorithm.InduceRules(aTable: DomlemDecisionTable; aArgs: IntArray): List<DomlemRule>;
begin
  var rules := new List<DomlemRule>;
  var pos := aTable.PositiveRegion(aArgs);
  var dirs: array of DomlemDirection := [DomlemDirection.Up, DomlemDirection.Down];

  for each certain in [true, false] do
    for each dir in dirs do
      begin
        var outcomes := new List<Integer>(
            Utils.RangeArray(aTable.Table.OutValCount - 1, if dir = DomlemDirection.Up then 1 else 0)
        );

        for each t in outcomes do
          begin
            var target: IntArray := nil;
            var basis:  IntArray := nil;
            if dir = DomlemDirection.Up then
              begin
                target := aTable.ClGeq(t);
                basis :=
                  if certain then aTable.LowerApproxGeq(target, aArgs)
                  else aTable.UpperApproxGeq(target, aArgs);
              end
            else
              begin
                target := aTable.ClLeq(t);
                basis :=
                  if certain then aTable.LowerApproxLeq(target, aArgs)
                  else aTable.UpperApproxLeq(target, aArgs);
              end;

            var uncovered: List<Integer> := nil;
            if certain then
              uncovered := new List<Integer>(basis)
            else
              begin
                uncovered := new List<Integer>;
                for each b in basis do
                  if not Utils.IntArrayContains(pos, b) then
                    uncovered.Add(b);
              end;
            uncovered.Sort((a,b) -> Utils.Compare(a,b));

            while uncovered.Count > 0 do
              begin
                var x := uncovered[0];
                var E := BuildConditions(aTable, x, aArgs, target, dir);

                var kind := 
                  if certain then DomlemRuleKind.Certain
                  else DomlemRuleKind.Possible;
                var rule := new DomlemRule(E, t, dir, kind);
                rules.Add(rule);
                var covers := rule.CoversSet(aTable, Utils.ListToArray(uncovered));
                for each c in covers do
                  uncovered.Exclude(c);
              end;
          end;
      end;
  result := rules;
end;

method DomlemAlgorithm.Classify(aTable: DomlemDecisionTable; aRules: List<DomlemRule>; aRule: Integer; out lo: Integer; out hi: Integer): List<DomlemRule>;
begin
  lo := 0;
  hi := aTable.Table.OutValCount - 1;
  result := new List<DomlemRule>;
  for each r in aRules do
    if r.Covers(aTable, aRule) then
      begin
        result.Add(r);
        var o := r.Outcome;
        if r.Direction = DomlemDirection.Up then
          lo := Math.Max(lo, o)
        else
          hi := Math.Min(hi, o);
      end;
end;

{$ENDREGION}

end.
