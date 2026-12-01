import { ReactNode, useCallback, useEffect, useState } from "react";
import { assignmentApi } from "../../api/assignment";
import { casesApi } from "../../api/cases";
import { clinicalNotesApi, formatUtc } from "../../api/clinicalNotes";
import type { ChartContext, ClinicalNote, NoteAddendum } from "../../api/clinicalNotes";
import type { Assignment } from "../../types";
import { NoteBody } from "../ClinicalNotes/NoteBody";
import { useNoteTemplates } from "../../hooks/useNoteTemplates";
import type { NoteTemplate } from "../../api/noteTemplates";
import "../ClinicalNotes/clinicalNotes.css";
import { PageHeader } from "../PageHeader";
import { AllergyBanner } from "../AllergyBanner";
import { StatusBadge } from "../StatusBadge";
import "./assignmentNote.css";

interface StudentNoteViewProps {
  assignment: Assignment;
  studentName: string;
  actions?: ReactNode; // Sign off / Send back, when the work is submitted
  review?: ReactNode; // instructor feedback / Sign off / Send back, shown under the note
  onRefresh?: () => void; // also reload the assignment, in case its status changed
  onBack: () => void;
}

// Instructor view of a student's SOAP note: the latest saved draft, read-only.
// Unsaved typing on the student's side isn't visible until they save.
export function StudentNoteView({ assignment, studentName, actions, review, onRefresh, onBack }: StudentNoteViewProps) {
  // Note types, for drawing non-SOAP notes from their template
  const { templates } = useNoteTemplates();
  const [note, setNote] = useState<ClinicalNote | null>(null);
  const [chart, setChart] = useState<ChartContext | null>(null);
  const [addenda, setAddenda] = useState<NoteAddendum[]>([]);
  const [correctionError, setCorrectionError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    try {
      setLoading(true);
      setAddenda([]);
      setCorrectionError(null);
      const c = await casesApi.get(assignment.case_id);
      const [ctx, saved] = await Promise.all([
        clinicalNotesApi.context(c.patient_id),
        assignmentApi.note(assignment.assignment_id),
      ]);
      setChart(ctx);
      setNote(saved);
      setError(null);

      if (saved && assignment.encounter_status === "signed") {
        try {
          const corrections = await clinicalNotesApi.addenda(saved.note_id);
          setAddenda(corrections);
        } catch (err) {
          setCorrectionError(
            err instanceof Error ? err.message : "Failed to load corrections"
          );
        }
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load note");
    } finally {
      setLoading(false);
    }
  }, [assignment.assignment_id, assignment.case_id, assignment.encounter_status]);

  useEffect(() => {
    load();
  }, [load]);

  return (
    <div className="ui-page">
      <PageHeader
        back={{ label: "Assigned Cases", onClick: onBack }}
        title={
          <>
            {studentName} · Case #{assignment.case_id}
            {assignment.patient_name && ` · ${assignment.patient_name}`}
          </>
        }
        description={`${assignment.chief_complaint ?? "No chief complaint"} · ${assignment.course ?? "No course"}`}
        actions={<StatusBadge status={assignment.encounter_status} />}
      />

      <div className="assignment-note-toolbar">
        <span className="ui-muted">
          {note
            ? `Version ${note.current_version} · last saved ${formatUtc(note.last_modified_at)}`
            : "No draft saved yet"}
        </span>
        <button type="button" className="ui-button ui-button--secondary ui-button--small" onClick={() => { load(); onRefresh?.(); }} disabled={loading}>
          Refresh
        </button>
        {actions}
      </div>

      {error && <p className="ui-error">{error}</p>}
      {loading && <p className="ui-row-empty">Loading note…</p>}

      {!loading && note && chart && (
        <>
          <AllergyBanner allergies={chart.allergies} />
          <p className="assignment-note-banner">Read-only: this is the student's latest saved draft.</p>
          <div className="clinical-notes">
          <NoteBody
              noteType={note.note_type}
              template={templates.find((t) => t.id === note.note_type) as NoteTemplate | undefined}
              content={note.content}
              context={chart}
              disabled
              onChange={() => {}}
            />
          </div>
        </>
      )}

      {!loading && note && assignment.encounter_status === "signed" && (
        <section className="assignment-note-corrections">
          <h3>Student Correction History</h3>
          <p className="ui-muted">
            Corrections submitted after approval.
            The original clinical note remains unchanged.
          </p>

          {correctionError ? (
            <p className="ui-error">{correctionError}</p>
          ) : addenda.length === 0 ? (
            <p className="ui-muted">No corrections submitted.</p>
          ) : (
            <div className="assignment-note-correction-history">
              {addenda.map((item) => (
                <div key={item.addendum_id} className="assignment-note-correction-item">
                  <p>{item.content}</p>
                  <small className="ui-muted">
                    Submitted: {formatUtc(item.created_at)}
                  </small>
                </div>
              ))}
            </div>
          )}
        </section>
      )}

      {!loading && review}
    </div>
  );
}
