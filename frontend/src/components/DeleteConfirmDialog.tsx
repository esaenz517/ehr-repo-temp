
import { useEffect, useRef } from "react";

type DeleteConfirmDialogProps = {
  open: boolean;
  message: string;
  onConfirm: () => void;
  onCancel: () => void;
};

export function DeleteConfirmDialog({
  open,
  message,
  onConfirm,
  onCancel,
}: DeleteConfirmDialogProps) {
  const dialogRef = useRef<HTMLDialogElement>(null);

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open && !dialog.open) {
      dialog.showModal();
    } else if (!open && dialog.open) {
      dialog.close();
    }
  }, [open]);

  return (
    <dialog
      ref={dialogRef}
      className="delete-confirm-dialog"
      aria-labelledby="delete-confirm-title"
      aria-describedby="delete-confirm-message"
      onCancel={(event) => {
        event.preventDefault();
        onCancel();
      }}
    >
      <div className="delete-confirm-content">
        <h2 id="delete-confirm-title">Confirm Deletion</h2>

        <p id="delete-confirm-message">{message}</p>

        <div className="delete-confirm-actions">
          <button
            type="button"
            className="ui-button ui-button--secondary"
            onClick={onCancel}
          >
            Cancel
          </button>

          <button
            type="button"
            className="ui-button ui-button--danger"
            onClick={onConfirm}
          >
            Delete
          </button>
        </div>
      </div>
    </dialog>
  );
}
