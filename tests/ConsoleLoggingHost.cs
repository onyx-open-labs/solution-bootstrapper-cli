// Controlled host for behavioral tests; no dependency beyond PowerShell itself.
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Management.Automation;
using System.Management.Automation.Host;
using System.Security;

public sealed class ConsoleLoggingHost : PSHost
{
    private readonly Guid id = Guid.NewGuid();
    public readonly ConsoleLoggingUI TestUI = new ConsoleLoggingUI();
    public override Guid InstanceId { get { return id; } }
    public override string Name { get { return "Visual Studio Code Host"; } }
    public override Version Version { get { return new Version(1, 0); } }
    public override CultureInfo CurrentCulture { get { return CultureInfo.InvariantCulture; } }
    public override CultureInfo CurrentUICulture { get { return CultureInfo.InvariantCulture; } }
    public override PSHostUserInterface UI { get { return TestUI; } }
    public override void SetShouldExit(int exitCode) { throw new InvalidOperationException("Must not exit caller."); }
    public override void EnterNestedPrompt() { throw new NotSupportedException(); }
    public override void ExitNestedPrompt() { throw new NotSupportedException(); }
    public override void NotifyBeginApplication() { }
    public override void NotifyEndApplication() { }
}

public sealed class ConsoleLoggingUI : PSHostUserInterface
{
    public string Input = "";
    public bool Cancel;
    public Action OnRead;
    public override PSHostRawUserInterface RawUI { get { return null; } }
    public override string ReadLine()
    {
        if (OnRead != null) OnRead();
        if (Cancel) throw new PipelineStoppedException();
        return Input;
    }
    public override SecureString ReadLineAsSecureString() { throw new NotSupportedException(); }
    public override void Write(string value) { }
    public override void Write(ConsoleColor foreground, ConsoleColor background, string value) { }
    public override void WriteLine(string value) { }
    public override void WriteErrorLine(string value) { }
    public override void WriteDebugLine(string value) { }
    public override void WriteProgress(long sourceId, ProgressRecord record) { }
    public override void WriteVerboseLine(string value) { }
    public override void WriteWarningLine(string value) { }
    public override Dictionary<string, PSObject> Prompt(string caption, string message, Collection<FieldDescription> descriptions) { throw new NotSupportedException(); }
    public override PSCredential PromptForCredential(string caption, string message, string user, string target) { throw new NotSupportedException(); }
    public override PSCredential PromptForCredential(string caption, string message, string user, string target, PSCredentialTypes types, PSCredentialUIOptions options) { throw new NotSupportedException(); }
    public override int PromptForChoice(string caption, string message, Collection<ChoiceDescription> choices, int defaultChoice) { throw new NotSupportedException(); }
}
